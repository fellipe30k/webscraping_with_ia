#!/bin/bash

echo "🤖 Verificando e baixando modelo de IA..."

# Lista de modelos para tentar (do mais rápido para o mais preciso)
MODELS=("llama3.2:1b" "gemma2:2b" "llama3.2:3b" "llama3.2")

download_model() {
    local model=$1
    echo "📥 Tentando baixar modelo: $model"
    
    if ollama pull "$model"; then
        echo "✅ Modelo $model baixado com sucesso!"
        return 0
    else
        echo "❌ Falha ao baixar modelo $model"
        return 1
    fi
}

# Verificar se já existe algum modelo
if ollama list | grep -q "llama3.2"; then
    echo "✅ Modelo já existe, pulando download"
    exit 0
fi

# Tentar baixar modelos em ordem de preferência
for model in "${MODELS[@]}"; do
    if download_model "$model"; then
        echo "🎉 Modelo $model está pronto para uso!"
        exit 0
    fi
    echo "⏳ Tentando próximo modelo..."
done

echo "❌ Não foi possível baixar nenhum modelo. Verifique sua conexão com a internet."
exit 1