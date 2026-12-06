import { registerSW } from 'virtual:pwa-register';

// Offline support. When a new version is deployed, the new service worker takes over and the
// page reloads once, so a normal refresh always shows the latest site.
export function setupPWA() {
  const updateSW = registerSW({
    immediate: true,
    onRegisteredSW(_url: string, reg: ServiceWorkerRegistration | undefined) {
      if (!reg) return;
      // Check for a new version when the tab comes back into view, and every 30 minutes.
      const check = () => reg.update().catch(() => {});
      document.addEventListener('visibilitychange', () => document.visibilityState === 'visible' && check());
      setInterval(check, 30 * 60 * 1000);
    },
  });
  return updateSW;
}
