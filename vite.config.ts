import { defineConfig } from 'vite';
import { resolve } from 'node:path';

export default defineConfig({
  resolve: {
    alias: {
      '@game': resolve(__dirname, 'src/game'),
      '@scenes': resolve(__dirname, 'src/scenes'),
      '@ui': resolve(__dirname, 'src/ui'),
      '@bot': resolve(__dirname, 'src/bot'),
    },
  },
  build: {
    target: 'es2022',
    sourcemap: true,
  },
});
