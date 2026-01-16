#!/bin/bash

# 🔍 SCRIPT DI VERIFICA CONFIGURAZIONE
# Verifica che tutto sia configurato correttamente per il deploy

echo "🔍 VERIFICA CONFIGURAZIONE DEPLOY"
echo "=================================="
echo ""

# Colori
GREEN='\033[0;32m'
RED='\033[0;31m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Contatori
ERRORS=0
WARNINGS=0

# 1. Verifica vite.config.ts
echo "📋 Verifica vite.config.ts..."
if grep -q "outDir: 'dist'" vite.config.ts 2>/dev/null; then
    echo -e "${GREEN}✅ vite.config.ts usa 'dist'${NC}"
else
    echo -e "${RED}❌ vite.config.ts NON usa 'dist'${NC}"
    ERRORS=$((ERRORS + 1))
fi

# 2. Verifica vercel.json
echo "📋 Verifica vercel.json..."
if grep -q '"outputDirectory": "dist"' vercel.json 2>/dev/null; then
    echo -e "${GREEN}✅ vercel.json usa 'dist'${NC}"
else
    echo -e "${RED}❌ vercel.json NON usa 'dist'${NC}"
    ERRORS=$((ERRORS + 1))
fi

# 3. Verifica netlify.toml
echo "📋 Verifica netlify.toml..."
if [ -f "netlify.toml" ]; then
    if grep -q 'publish = "dist"' netlify.toml; then
        echo -e "${GREEN}✅ netlify.toml usa 'dist'${NC}"
    else
        echo -e "${RED}❌ netlify.toml NON usa 'dist'${NC}"
        ERRORS=$((ERRORS + 1))
    fi
else
    echo -e "${YELLOW}⚠️  netlify.toml non trovato (OK se usi solo Vercel)${NC}"
    WARNINGS=$((WARNINGS + 1))
fi

# 4. Verifica tsconfig.json
echo "📋 Verifica tsconfig.json..."
if grep -q '"dist"' tsconfig.json 2>/dev/null; then
    echo -e "${GREEN}✅ tsconfig.json esclude 'dist'${NC}"
else
    echo -e "${YELLOW}⚠️  tsconfig.json potrebbe non escludere 'dist'${NC}"
    WARNINGS=$((WARNINGS + 1))
fi

# 5. Verifica .gitignore
echo "📋 Verifica .gitignore..."
if [ -f ".gitignore" ]; then
    if grep -q "dist/" .gitignore; then
        echo -e "${GREEN}✅ .gitignore ignora 'dist/'${NC}"
    else
        echo -e "${YELLOW}⚠️  .gitignore potrebbe non ignorare 'dist/'${NC}"
        WARNINGS=$((WARNINGS + 1))
    fi
else
    echo -e "${YELLOW}⚠️  .gitignore non trovato${NC}"
    WARNINGS=$((WARNINGS + 1))
fi

# 6. Verifica plugin figma
echo "📋 Verifica plugin figma-asset..."
if [ -f "vite-plugin-figma-asset.ts" ]; then
    echo -e "${GREEN}✅ Plugin figma-asset trovato${NC}"
else
    echo -e "${RED}❌ Plugin figma-asset NON trovato${NC}"
    ERRORS=$((ERRORS + 1))
fi

# 7. Verifica package.json
echo "📋 Verifica package.json..."
if grep -q '"build": "vite build"' package.json 2>/dev/null; then
    echo -e "${GREEN}✅ Script build configurato${NC}"
else
    echo -e "${RED}❌ Script build NON trovato${NC}"
    ERRORS=$((ERRORS + 1))
fi

# 8. Verifica node_modules
echo "📋 Verifica node_modules..."
if [ -d "node_modules" ]; then
    echo -e "${GREEN}✅ Dependencies installate${NC}"
else
    echo -e "${YELLOW}⚠️  node_modules non trovato - esegui 'npm install'${NC}"
    WARNINGS=$((WARNINGS + 1))
fi

echo ""
echo "=================================="
echo "📊 RISULTATI"
echo "=================================="

if [ $ERRORS -eq 0 ]; then
    echo -e "${GREEN}✅ Nessun errore critico!${NC}"
else
    echo -e "${RED}❌ Trovati $ERRORS errori critici${NC}"
fi

if [ $WARNINGS -gt 0 ]; then
    echo -e "${YELLOW}⚠️  $WARNINGS warnings (non critici)${NC}"
fi

echo ""

if [ $ERRORS -eq 0 ]; then
    echo "🎯 PROSSIMI PASSI:"
    echo "===================="
    echo ""
    echo "1. Test build locale:"
    echo "   npm run build"
    echo ""
    echo "2. Verifica output:"
    echo "   ls -la dist/"
    echo ""
    echo "3. Se OK, deploy:"
    echo "   vercel --prod"
    echo "   O: netlify deploy --prod"
    echo ""
    echo -e "${GREEN}🚀 PRONTO PER IL DEPLOY!${NC}"
    exit 0
else
    echo "🆘 AZIONI NECESSARIE:"
    echo "====================="
    echo ""
    echo "Correggi gli errori sopra prima del deploy."
    echo ""
    echo "Leggi la documentazione:"
    echo "  → /DEPLOY_READY.md"
    echo "  → /FINAL_FIX.txt"
    echo ""
    echo -e "${RED}❌ NON PRONTO - CORREGGI ERRORI${NC}"
    exit 1
fi
