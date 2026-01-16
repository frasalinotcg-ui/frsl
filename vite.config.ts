import { defineConfig } from 'vite';
import react from '@vitejs/plugin-react';
import path from 'path';
import { figmaAssetPlugin } from './vite-plugin-figma-asset';

export default defineConfig({
  plugins: [react(), figmaAssetPlugin()],
  resolve: {
    alias: {
      '@': path.resolve(__dirname, '.'),
    },
    extensions: ['.tsx', '.ts', '.jsx', '.js', '.json']
  },
  build: {
    outDir: 'build',
    emptyOutDir: true,
    rollupOptions: {
      output: {
        manualChunks: undefined,
      },
    },
  },
});