#!/bin/bash

echo "🔍 VERIFICA ALIAS @/ - FINALE"
echo "=============================="
echo ""

# Check 1: Tutti gli import usano @/
echo "📋 Check 1: Import con alias @/ ..."
ALIAS_COUNT=$(grep -r "from ['\"]@/" --include="*.tsx" --include="*.ts" . 2>/dev/null | grep -v node_modules | wc -l)

if [ "$ALIAS_COUNT" -gt "0" ]; then
  echo "   ✅ OK - Trovati $ALIAS_COUNT import con alias @/"
else
  echo "   ⚠️  WARNING - Nessun import con alias @/"
fi

# Check 2: Nessun import relativo nei file principali
echo "📋 Check 2: Import relativi nei file principali..."
RELATIVE=$(grep -r "from ['\"]\.\.?/" --include="*.tsx" App.tsx components/CVPage.tsx components/PortfolioPage.tsx components/ProjectDetail.tsx 2>/dev/null | grep -v node_modules | grep -v "from 'figma:" | grep -v "from 'motion" | wc -l)

if [ "$RELATIVE" -eq "0" ]; then
  echo "   ✅ OK - Nessun import relativo nei file principali"
else
  echo "   ⚠️  Trovati $RELATIVE import relativi (potrebbero essere OK se in components/ui)"
fi

# Check 3: vite.config.ts ha alias
echo "📋 Check 3: vite.config.ts configurato..."
if grep -q "alias:" vite.config.ts && grep -q "'@'" vite.config.ts; then
  echo "   ✅ OK - Alias '@' configurato"
else
  echo "   ❌ ERRORE - Alias mancante"
  exit 1
fi

# Check 4: tsconfig.json ha paths
echo "📋 Check 4: tsconfig.json configurato..."
if grep -q '"@/\*"' tsconfig.json; then
  echo "   ✅ OK - Paths '@/*' configurato"
else
  echo "   ❌ ERRORE - Paths mancante"
  exit 1
fi

# Check 5: tsconfig.json usa moduleResolution: node
echo "📋 Check 5: moduleResolution..."
if grep -q '"moduleResolution": "node"' tsconfig.json; then
  echo "   ✅ OK - moduleResolution: node"
else
  echo "   ⚠️  WARNING - moduleResolution non è 'node'"
fi

echo ""
echo "✅✅✅ VERIFICA COMPLETATA! ✅✅✅"
echo ""
echo "📊 STATISTICHE:"
echo "   • Import con @/: $ALIAS_COUNT"
echo "   • Import relativi: $RELATIVE"
echo ""
echo "🚀 PRONTO PER IL DEPLOY!"
echo ""
echo "Esegui:"
echo "  npm run build      # Test locale"
echo "  vercel --prod      # Deploy production"
echo ""
