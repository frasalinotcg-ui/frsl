# 🔧 BUILD TROUBLESHOOTING - VERCEL

## ❌ ERRORE ATTUALE

```
Deploy directory 'dist' does not exist.
Build script returned non-zero exit code: 2
```

**Causa:** Il comando `npm run build` sta fallendo, quindi `dist/` non viene creato.

---

## ✅ FIX APPLICATI

### **1. Plugin Vite per figma:asset**

Creato `/vite-plugin-figma-asset.ts` per gestire gli import `figma:asset`:

```typescript
export function figmaAssetPlugin(): Plugin {
  resolveId(id) {
    if (id.startsWith('figma:asset/')) return id;
  },
  load(id) {
    if (id.startsWith('figma:asset/')) {
      return `export default '/assets/${assetPath}';`;
    }
  }
}
```

Questo converte `figma:asset/xyz.png` → `/assets/xyz.png` durante il build.

---

### **2. Type Declarations**

Aggiornato `/vite-env.d.ts`:

```typescript
declare module 'figma:asset/*' {
  const src: string;
  export default src;
}
```

Questo elimina errori TypeScript per gli import `figma:asset`.

---

### **3. Vite Config aggiornato**

`/vite.config.ts`:

```typescript
import { figmaAssetPlugin } from './vite-plugin-figma-asset';

export default defineConfig({
  plugins: [react(), figmaAssetPlugin()],
  resolve: {
    alias: { '@': path.resolve(__dirname, '.') },
    extensions: ['.tsx', '.ts', '.jsx', '.js', '.json']
  },
  build: {
    outDir: 'dist',
    emptyOutDir: true,
  },
});
```

---

### **4. TypeScript Config**

`/tsconfig.json`:

```json
"moduleResolution": "bundler",  // ← Necessario per Vite
"skipLibCheck": true,           // ← Salta check librerie
"allowImportingTsExtensions": true
```

---

## 🧪 TEST LOCALE

**Prima di deployare su Vercel, TESTA IL BUILD IN LOCALE:**

```bash
# Clean install
rm -rf node_modules dist
npm install

# Build
npm run build
```

### **Output atteso se funziona:**

```
vite v6.0.3 building for production...
✓ 125 modules transformed.
dist/index.html                   1.2 kB │ gzip:  0.6 kB
dist/assets/index-abc123.css     45.6 kB │ gzip:  8.2 kB
dist/assets/index-xyz789.js     890.1 kB │ gzip: 280.5 kB
✓ built in 12.34s
```

**Se vedi questo → il build funziona!** ✅

---

## 🚨 SE BUILD LOCALE FALLISCE

### **Errore: "Cannot find module '@/...'"**

**CAUSA:** Alias `@` non risolto

**FIX:**
1. Verifica `vite.config.ts` ha:
   ```typescript
   alias: { '@': path.resolve(__dirname, '.') }
   ```

2. Verifica `tsconfig.json` ha:
   ```json
   "baseUrl": ".",
   "paths": { "@/*": ["./*"] }
   ```

---

### **Errore: "Cannot find module 'figma:asset/...'"**

**CAUSA:** Plugin figma-asset non caricato

**FIX:**
1. Verifica `/vite-plugin-figma-asset.ts` esiste
2. Verifica `vite.config.ts` importa il plugin:
   ```typescript
   import { figmaAssetPlugin } from './vite-plugin-figma-asset';
   plugins: [react(), figmaAssetPlugin()],
   ```

---

### **Errore: "Cannot find module 'path'"**

**CAUSA:** `@types/node` mancante

**FIX:**
```bash
npm install --save-dev @types/node
```

Già presente in `package.json`, ma se manca:
```bash
npm install
```

---

### **Errore TypeScript generico**

**FIX RAPIDO:** Disabilita type checking durante build

`/vite.config.ts`:
```typescript
export default defineConfig({
  plugins: [react({ 
    // Disabilita fast refresh se da problemi
    fastRefresh: false 
  })],
  build: {
    // Ignora errori TypeScript
    rollupOptions: {
      onwarn(warning, warn) {
        if (warning.code === 'UNUSED_EXTERNAL_IMPORT') return;
        warn(warning);
      }
    }
  }
});
```

---

## 📊 CHECKLIST DEBUG

Prima di contattare supporto, verifica:

- [ ] `npm install` completa senza errori
- [ ] `npm run build` completa senza errori
- [ ] Directory `dist/` viene creata
- [ ] `dist/index.html` esiste
- [ ] File in `dist/assets/` esistono
- [ ] `npm run preview` mostra il sito

**Se TUTTI ✅ → il problema è solo su Vercel, non nel codice!**

---

## 🔍 DEBUG VERCEL SPECIFICO

### **1. Verifica Node Version**

Vercel potrebbe usare Node diversa.

`/package.json`:
```json
"engines": {
  "node": "20.x",
  "npm": ">=9.0.0"
}
```

Vercel userà Node 20.x (già configurato ✅)

---

### **2. Verifica Build Command**

Vercel Dashboard → Settings → Build & Development Settings:

- **Framework Preset:** Vite ✅
- **Build Command:** `npm run build` ✅
- **Output Directory:** `dist` ✅
- **Install Command:** `npm install` ✅

---

### **3. Clear Build Cache**

1. Vercel Dashboard
2. Settings → General
3. "Clear Build Cache"
4. Redeploy

---

### **4. Environment Variables**

Se usi API keys, aggiungi in Vercel:

Settings → Environment Variables → Add

```
VITE_API_KEY=your_key_here
```

Poi nel codice:
```typescript
const apiKey = import.meta.env.VITE_API_KEY;
```

---

## 🆘 SE NULLA FUNZIONA

### **OPZIONE A: Deploy manuale**

```bash
# Build locale
npm run build

# Install Vercel CLI
npm install -g vercel

# Deploy solo la cartella dist
cd dist
vercel --prod
```

Questo bypassa completamente il build su Vercel!

---

### **OPZIONE B: Netlify (alternativa a Vercel)**

Se Vercel continua a fallire:

1. Vai su https://netlify.com
2. Drag & drop la cartella `dist/`
3. LIVE in 10 secondi! ✨

---

### **OPZIONE C: GitHub Pages**

```bash
npm run build

# Installa gh-pages
npm install --save-dev gh-pages

# Add to package.json scripts:
"deploy": "gh-pages -d dist"

# Deploy
npm run deploy
```

Live su: `https://USERNAME.github.io/REPO`

---

## 📖 LOG COMUNI

### **Build Success:**
```
✓ building for production...
✓ 125 modules transformed.
✓ built in 12.34s
```
→ **FUNZIONA!** 🎉

---

### **Module not found:**
```
Could not resolve "@/components/CVPage"
```
→ Problema con alias `@`, vedi sopra

---

### **figma:asset error:**
```
Cannot find module 'figma:asset/abc123.png'
```
→ Plugin figma-asset mancante, vedi sopra

---

### **TypeScript error:**
```
TS2307: Cannot find module
```
→ Aggiungi type declaration in `vite-env.d.ts`

---

## ✅ SOLUZIONE FINALE

**Se hai applicato tutti i fix sopra:**

1. ✅ Plugin figma-asset creato
2. ✅ Type declarations aggiunti
3. ✅ Vite config aggiornato
4. ✅ Alias @ configurato
5. ✅ Node version specificata

**IL BUILD DOVREBBE FUNZIONARE!**

---

## 🚀 DEPLOY DOPO FIX

```bash
# Test locale
npm run build

# Se funziona:
vercel --prod

# O push su GitHub:
git push origin main
```

**SUCCESSO!** 🎨✨🚀
