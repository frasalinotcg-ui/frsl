import { Plugin } from 'vite';

export function figmaAssetPlugin(): Plugin {
  return {
    name: 'vite-plugin-figma-asset',
    resolveId(id) {
      if (id.startsWith('figma:asset/')) {
        return id;
      }
      return null;
    },
    load(id) {
      if (id.startsWith('figma:asset/')) {
        const assetPath = id.replace('figma:asset/', '');
        // Return a placeholder or empty export for build
        return `export default '/assets/${assetPath}';`;
      }
      return null;
    }
  };
}
