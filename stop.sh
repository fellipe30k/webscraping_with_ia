#!/bin/bash

echo "🛑 Parando sistema de webscraping..."

# Parar containers
docker compose down

echo "🧹 Limpando recursos..."

# Opcional: remover volumes (descomente se quiser limpar dados do Ollama)
# docker compose down -v

echo "✅ Sistema parado com sucesso!"
echo ""
echo "💡 Para reiniciar, execute: ./start.sh"