// Google sign-in + progress sync (Firebase Auth + Firestore).
// Loaded on demand from src/lib/account.ts, so guests never download the Firebase SDK.
import { initializeApp } from 'firebase/app';
import {
  GoogleAuthProvider, browserLocalPersistence, getAuth, getRedirectResult, onAuthStateChanged,
  setPersistence, signInWithPopup, signInWithRedirect, signOut as fbSignOut, type User,
} from 'firebase/auth';
import {
  deleteDoc, doc, getDoc, initializeFirestore, onSnapshot, persistentLocalCache, serverTimestamp, setDoc,
  type Unsubscribe,
} from 'firebase/firestore';
import { firebaseConfig } from './firebaseConfig';
import { pickSynced, useAppStore, type QuizRecord, type SyncedData, type WordProgress } from '@/store/useAppStore';
import { setSignedInFlag, useAuth } from '@/store/useAuth';

// On the live site, sign in through the site's own domain (Firebase Hosting serves /__/auth/ there),
// which avoids third-party-cookie problems on Safari and mobile browsers.
const host = typeof location !== 'undefined' ? location.host : '';
const authDomain = host.endsWith('.web.app') || host.endsWith('.firebaseapp.com') ? host : firebaseConfig.authDomain;

const app = initializeApp({ ...firebaseConfig, authDomain });
const auth = getAuth(app);
const db = initializeFirestore(app, { localCache: persistentLocalCache() });
const clientId = Math.random().toString(36).slice(2);

let stopRemote: Unsubscribe | null = null;
let stopLocal: (() => void) | null = null;
let pushTimer: ReturnType<typeof setTimeout> | undefined;
let applyingRemote = false;

const toUser = (u: User) => ({
  uid: u.uid,
  name: u.displayName ?? u.email?.split('@')[0] ?? 'Student',
  email: u.email ?? '',
  photo: u.photoURL,
});

const hasProgress = (s: SyncedData) =>
  s.xp > 0 || s.favorites.length > 0 || s.learned.length > 0 || Object.keys(s.progress).length > 0;

/** First sign-in on a device: combine what the guest did here with what's saved in the account. */
function merge(local: SyncedData, remote: SyncedData): SyncedData {
  const progress: Record<string, WordProgress> = { ...remote.progress };
  for (const [id, p] of Object.entries(local.progress)) {
    const r = progress[id];
    progress[id] = r
      ? { views: Math.max(r.views, p.views), attempts: Math.max(r.attempts, p.attempts), correct: Math.max(r.correct, p.correct), lastSeen: Math.max(r.lastSeen, p.lastSeen) }
      : p;
  }
  const quiz = new Map<number, QuizRecord>();
  for (const q of [...remote.quizHistory, ...local.quizHistory]) quiz.set(q.at, q);
  const newer = (remote.lastStudyDay ?? '') >= (local.lastStudyDay ?? '') ? remote : local;
  return {
    displayName: remote.displayName || local.displayName,
    favorites: Array.from(new Set([...local.favorites, ...remote.favorites])),
    learned: Array.from(new Set([...local.learned, ...remote.learned])),
    progress,
    xp: Math.max(local.xp, remote.xp),
    streak: newer.streak,
    lastStudyDay: newer.lastStudyDay,
    quizHistory: [...quiz.values()].sort((a, b) => b.at - a.at).slice(0, 50),
    settings: { ...local.settings, ...remote.settings },
  };
}

function apply(data: Partial<SyncedData>) {
  applyingRemote = true;
  useAppStore.getState().applySynced(data);
  applyingRemote = false;
}

async function push(uid: string) {
  useAuth.setState({ sync: 'syncing' });
  try {
    await setDoc(doc(db, 'users', uid), { ...pickSynced(useAppStore.getState()), updatedAt: serverTimestamp(), updatedBy: clientId });
    useAuth.setState({ sync: navigator.onLine ? 'synced' : 'offline' });
  } catch (e) {
    console.error('Sync failed', e);
    useAuth.setState({ sync: 'error' });
  }
}

async function startSync(user: User) {
  const ref = doc(db, 'users', user.uid);
  useAuth.setState({ sync: 'syncing' });
  try {
    const snap = await getDoc(ref);
    const local = pickSynced(useAppStore.getState());
    if (snap.exists()) {
      const remote = snap.data() as SyncedData;
      apply(hasProgress(local) ? merge(local, remote) : remote);
    }
    if (!useAppStore.getState().displayName) apply({ displayName: user.displayName?.split(' ')[0] ?? '' });
    await push(user.uid);
  } catch (e) {
    console.error('Initial sync failed', e);
    useAuth.setState({ sync: 'error' });
  }

  // Changes made on another device arrive here.
  stopRemote = onSnapshot(ref, (s) => {
    if (s.metadata.hasPendingWrites || !s.exists()) return;
    const data = s.data();
    if (data.updatedBy === clientId) return;
    apply(data as SyncedData);
    useAuth.setState({ sync: 'synced' });
  });

  // Local changes are saved to the account a moment after the student stops clicking.
  stopLocal = useAppStore.subscribe((state, prev) => {
    if (applyingRemote) return;
    const changed = (Object.keys(pickSynced(state)) as (keyof SyncedData)[]).some((k) => state[k] !== prev[k]);
    if (!changed) return;
    clearTimeout(pushTimer);
    pushTimer = setTimeout(() => push(user.uid), 1200);
  });
}

function stopSync() {
  stopRemote?.();
  stopLocal?.();
  stopRemote = stopLocal = null;
  clearTimeout(pushTimer);
}

let started = false;
export function init() {
  if (started) return;
  started = true;
  setPersistence(auth, browserLocalPersistence).catch(() => {});
  getRedirectResult(auth).catch((e) => useAuth.setState({ error: friendlyError(e) }));
  let currentUid: string | null = null;
  onAuthStateChanged(auth, (u) => {
    if (u) {
      setSignedInFlag(true);
      useAuth.setState({ status: 'signedIn', user: toUser(u), error: null });
      if (currentUid !== u.uid) {
        currentUid = u.uid;
        stopSync();
        void startSync(u);
      }
    } else {
      currentUid = null;
      stopSync();
      setSignedInFlag(false);
      useAuth.setState({ status: 'signedOut', user: null, sync: 'idle' });
    }
  });
}

export async function signIn() {
  init();
  useAuth.setState({ status: 'signingIn', error: null });
  const provider = new GoogleAuthProvider();
  provider.setCustomParameters({ prompt: 'select_account' });
  try {
    await signInWithPopup(auth, provider);
  } catch (e) {
    const code = (e as { code?: string }).code ?? '';
    if (code === 'auth/popup-blocked' || code === 'auth/operation-not-supported-in-this-environment') {
      await signInWithRedirect(auth, provider);
      return;
    }
    useAuth.setState({
      status: auth.currentUser ? 'signedIn' : 'signedOut',
      error: code === 'auth/popup-closed-by-user' || code === 'auth/cancelled-popup-request' ? null : friendlyError(e),
    });
  }
}

export async function signOut() {
  // Save any last change first, then sign out and clear this device.
  const uid = auth.currentUser?.uid;
  if (uid && pushTimer) {
    clearTimeout(pushTimer);
    await push(uid);
  }
  stopSync();
  await fbSignOut(auth);
  useAppStore.getState().clearForSignOut();
}

function friendlyError(e: unknown): string {
  const code = (e as { code?: string }).code ?? '';
  if (code === 'auth/network-request-failed') return 'No internet connection. Please try again.';
  if (code === 'auth/unauthorized-domain' || code === 'auth/operation-not-allowed') return 'Google sign-in isn’t available on this site yet.';
  return 'Sign-in didn’t work. Please try again.';
}

/** Removes the student's saved progress from Firestore, then signs out and clears this device. */
export async function deleteMyData() {
  const user = auth.currentUser;
  if (!user) return;
  clearTimeout(pushTimer);
  stopSync();
  await deleteDoc(doc(db, 'users', user.uid));
  // Deleting the sign-in record itself needs a recent login; if Google refuses, the data is already gone.
  await user.delete().catch(() => fbSignOut(auth));
  useAppStore.getState().clearForSignOut();
}
