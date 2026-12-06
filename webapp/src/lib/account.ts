// Thin wrapper that loads Firebase only when needed (a returning signed-in student, or a click on
// "Sign in"). Guests never download the Firebase SDK.
import { useAuth, wasSignedIn } from '@/store/useAuth';

export const accountsEnabled = true;

let loading: Promise<typeof import('./cloud')> | null = null;
const load = () =>
  (loading ??= import('./cloud').catch((e) => {
    loading = null;
    throw e;
  }));

/** Start downloading sign-in early (on hover/touch) so the Google popup opens straight away. */
export function preload() {
  void load().then((m) => m.init()).catch(() => {});
}

export function restoreSession() {
  if (wasSignedIn()) load().then((m) => m.init());
  else useAuth.setState({ status: 'signedOut' });
}

export async function signIn() {
  useAuth.setState({ status: 'signingIn', error: null });
  try {
    const m = await load();
    await m.signIn();
  } catch {
    useAuth.setState({ status: 'signedOut', error: 'Couldn’t load sign-in. Check your internet connection.' });
  }
}

export async function signOut() {
  const m = await load();
  await m.signOut();
}

export async function deleteMyData() {
  const m = await load();
  await m.deleteMyData();
}
