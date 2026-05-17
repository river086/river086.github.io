import { defineConfig } from 'vitest/config';
import solid from 'vite-plugin-solid';
import { VitePWA } from 'vite-plugin-pwa';

export default defineConfig({
  plugins: [
    solid(),
    VitePWA({
      registerType: 'autoUpdate',
      manifest: {
        name: 'SimLifeGame',
        short_name: 'SimLife',
        description: 'Live 25 years in 30 minutes — financial life simulation',
        theme_color: '#2196F3',
        background_color: '#667eea',
        display: 'standalone',
        start_url: '.',
      },
    }),
  ],
  test: {
    environment: 'jsdom',
  },
});
