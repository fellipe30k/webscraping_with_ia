#!/bin/bash

echo "🧪 Testando sistema de webscraping..."

# Verificar se o sistema está rodando
if ! curl -s http://localhost:4567/health > /dev/null; then
    echo "❌ Sistema não está rodando. Execute ./start.sh primeiro"
    exit 1
fi

echo "✅ Sistema está online!"
echo ""

# Teste 1: Health check
echo "🔍 Teste 1: Health check"
curl -s http://localhost:4567/health | jq .
echo ""

# Teste 2: Conexão com Ollama
echo "🔍 Teste 2: Testando conexão com IA"
curl -s http://localhost:4567/test-ollama | jq .
echo ""

# Teste 3: Webscraping simples
echo "🔍 Teste 3: Webscraping de exemplo"
curl -X POST http://localhost:4567/scrape \
  -H "Content-Type: application/json" \
  -d '{
    "links": ["https://www.google.com"],
    "prompt": "Extrair o título da página e qualquer texto relevante que encontrar"
  }' | jq .

echo ""
echo "✅ Testes concluídos!"
echo ""
echo "💡 Para testar com seus próprios sites:"
echo 'curl -X POST http://localhost:4567/scrape \'
echo '  -H "Content-Type: application/json" \'
echo '  -d '\''{'
echo '    "links": ["https://seu-site.com"],'
echo '    "prompt": "Sua instrução de extração aqui"'
echo '  }'\'' | jq .'