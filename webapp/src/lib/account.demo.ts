// The single-file demo has no sign-in (popups are blocked inside the preview frame).
import { useAuth } from '@/store/useAuth';

export const accountsEnabled = false;
export function restoreSession() {
  useAuth.setState({ status: 'signedOut' });
}
export async function signIn() {}
export async function signOut() {}
export function preload() {}
export async function deleteMyData() {}
