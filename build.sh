#!/bin/bash

echo "🔨 Fazendo build inicial do sistema com modelo de IA..."

# Verificar se Docker está rodando
if ! docker info &> /dev/null; then
    echo "❌ Docker não está rodando. Por favor, inicie o Docker primeiro."
    exit 1
fi

echo "📦 Fazendo build dos containers..."
docker compose build --no-cache

echo "🚀 Iniciando containers para download do modelo..."
docker compose up -d

echo "⏳ Aguardando download do modelo de IA (pode demorar alguns minutos na primeira vez)..."

# Aguardar mais tempo para download do modelo
for i in {1..120}; do
    if curl -s http://localhost:11435/api/tags | grep -q "llama3.2"; then
        echo "✅ Modelo baixado com sucesso!"
        break
    fi
    if [ $((i % 10)) -eq 0 ]; then
        echo "⏳ Ainda baixando modelo... ($i/120 - isso é normal na primeira vez)"
        # Mostrar progresso se possível
        docker compose logs ollama | tail -3
    fi
    sleep 5
done

# Verificar se o modelo foi baixado
if curl -s http://localhost:11435/api/tags | grep -q "llama3.2"; then
    echo "🎉 Build completo! Modelo de IA pronto para uso."
    
    # Testar webscraper
    echo "🔍 Testando webscraper..."
    sleep 5
    if curl -s http://localhost:4567/health > /dev/null; then
        echo "✅ Webscraper também está funcionando!"
    else
        echo "⚠️  Webscraper ainda inicializando, aguarde mais alguns segundos"
    fi
    
    echo ""
    echo "🎯 Sistema pronto! Próximas inicializações serão muito mais rápidas."
    echo "   Para usar: ./start.sh"
    echo "   Para testar: ./test.sh"
    
else
    echo "❌ Falha no download do modelo. Verifique logs:"
    docker compose logs ollama
    exit 1
fi