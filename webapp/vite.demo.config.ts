// Builds the whole app into one self-contained HTML file for the hosted demo.
import { defineConfig } from 'vite';
import react from '@vitejs/plugin-react';
import tailwindcss from '@tailwindcss/vite';
import { viteSingleFile } from 'vite-plugin-singlefile';
import { fileURLToPath, URL } from 'node:url';

export default defineConfig({
  define: { 'import.meta.env.VITE_DEMO': JSON.stringify('1') },
  resolve: {
    alias: {
      '@/pwa': fileURLToPath(new URL('./src/pwa.demo.ts', import.meta.url)),
      '@/lib/account': fileURLToPath(new URL('./src/lib/account.demo.ts', import.meta.url)),
      '@': fileURLToPath(new URL('./src', import.meta.url)),
      '@data': fileURLToPath(new URL('../assets/data', import.meta.url)),
    },
  },
  publicDir: false,
  plugins: [react(), tailwindcss(), viteSingleFile()],
  build: { outDir: 'dist-demo', assetsInlineLimit: 100000 },
});
