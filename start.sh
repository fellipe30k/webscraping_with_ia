#!/bin/bash

echo "🚀 Iniciando sistema de webscraping com IA..."

# Verificar se Docker está rodando
if ! docker info &> /dev/null; then
    echo "❌ Docker não está rodando. Por favor, inicie o Docker primeiro."
    exit 1
fi

echo "📦 Subindo containers (primeira vez pode demorar para baixar o modelo de IA)..."
docker compose up -d

echo "⏳ Aguardando serviços ficarem prontos..."
sleep 15

# Aguardar Ollama estar pronto
echo "🔄 Verificando status do Ollama..."
for i in {1..60}; do
    if curl -s http://localhost:11435/api/tags > /dev/null; then
        echo "✅ Ollama está online!"
        break
    fi
    echo "⏳ Aguardando Ollama (baixando modelo se necessário)... ($i/60)"
    sleep 5
done

# Verificar se webscraper está rodando
echo "🌐 Verificando webscraper..."
sleep 5
for i in {1..20}; do
    if curl -s http://localhost:4567/health > /dev/null; then
        echo "✅ Webscraper está online!"
        break
    fi
    echo "⏳ Aguardando webscraper... ($i/20)"
    sleep 1
done

echo ""
echo "🎉 Sistema iniciado com sucesso!"
echo ""
echo "📋 Informações do sistema:"
echo "  🔗 API Webscraper: http://localhost:4567"
echo "  🤖 Ollama API: http://localhost:11435"
echo ""
echo "📝 Endpoints disponíveis:"
echo "  GET  /health - Status da aplicação"
echo "  POST /scrape - Webscraping com IA"
echo "  GET  /test-ollama - Testar conexão com IA"
echo ""
echo "💡 Exemplo de uso:"
echo 'curl -X POST http://localhost:4567/scrape \'
echo '  -H "Content-Type: application/json" \'
echo '  -d '\''{'
echo '    "links": ["https://example.com"],'
echo '    "prompt": "Extrair título e descrição"'
echo '  }'\'''
echo ""
echo "📊 Para ver logs:"
echo "  docker compose logs -f webscraper"
echo "  docker compose logs -f ollama"