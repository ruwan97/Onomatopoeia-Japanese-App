import { create } from 'zustand';

export interface AuthUser {
  uid: string;
  name: string;
  email: string;
  photo: string | null;
}

export type SyncStatus = 'idle' | 'syncing' | 'synced' | 'offline' | 'error';

interface AuthState {
  /** 'unknown' until Firebase has restored any previous session. */
  status: 'unknown' | 'signedOut' | 'signingIn' | 'signedIn';
  user: AuthUser | null;
  sync: SyncStatus;
  error: string | null;
}

export const useAuth = create<AuthState>(() => ({
  status: 'unknown',
  user: null,
  sync: 'idle',
  error: null,
}));

// Remembers that this browser was signed in, so Firebase only loads for students who use sign-in.
export const SIGNED_IN_FLAG = 'onomatopoeia-signed-in';

export function wasSignedIn(): boolean {
  try {
    return localStorage.getItem(SIGNED_IN_FLAG) === '1';
  } catch {
    return false;
  }
}

export function setSignedInFlag(on: boolean) {
  try {
    if (on) localStorage.setItem(SIGNED_IN_FLAG, '1');
    else localStorage.removeItem(SIGNED_IN_FLAG);
  } catch {
    /* storage unavailable */
  }
}
