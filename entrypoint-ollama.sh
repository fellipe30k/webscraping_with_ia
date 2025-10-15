#!/bin/bash

echo "🚀 Iniciando Ollama com download automático de modelo..."

# Iniciar Ollama em background
/bin/ollama serve &
OLLAMA_PID=$!

# Aguardar Ollama estar pronto
echo "⏳ Aguardando Ollama inicializar..."
sleep 5

# Aguardar até Ollama estar respondendo
for i in {1..30}; do
    if curl -s http://localhost:11434/api/tags > /dev/null 2>&1; then
        echo "✅ Ollama está online!"
        break
    fi
    echo "⏳ Aguardando Ollama responder... ($i/30)"
    sleep 2
done

# Baixar modelo se necessário
if ! ollama list | grep -q "llama3.2"; then
    echo "📥 Modelo não encontrado, baixando..."
    /usr/local/bin/download-model.sh
else
    echo "✅ Modelo já está disponível!"
fi

# Manter processo principal em execução
echo "🎉 Ollama pronto para uso!"
wait $OLLAMA_PID