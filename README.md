# Webscraping com IA - Sistema Automatizado

Sistema completo de webscraping que utiliza Inteligência Artificial para extrair dados estruturados de páginas web.

## 🚀 Características

- **API REST simples** - Endpoint único para processar múltiplas URLs
- **Limpeza inteligente de HTML** - Remove JavaScript, CSS, classes grandes e elementos desnecessários
- **IA para extração** - Usa modelo Llama 3.2 (1B) para extrair dados baseado em prompts
- **Docker containerizado** - Fácil deployment e isolamento
- **Processamento em lote** - Processa múltiplas URLs em uma única requisição

## 📋 Pré-requisitos

- Docker e Docker Compose instalados
- Pelo menos 4GB de RAM disponível (para o modelo de IA)
- Conexão com internet (para baixar o modelo)

## 🔧 Instalação e Uso

### 1. Build inicial (primeira vez)

```bash
# Navegar para o diretório
cd /mnt/disco_931gb/ia_webscraping

# Build inicial com download automático do modelo (pode demorar 5-10 minutos)
./build.sh
```

O script `build.sh` vai:
- Fazer build dos containers Docker
- Baixar automaticamente o modelo de IA (llama3.2:1b)
- Verificar se tudo está funcionando
- **Próximas inicializações serão muito mais rápidas!**

### 2. Uso normal (após build inicial)

```bash
# Iniciar o sistema (rápido, modelo já baixado)
./start.sh
```

### 3. Testar a API

```bash
# Verificar se está funcionando
curl http://localhost:4567/health

# Testar conexão com IA
curl http://localhost:4567/test-ollama
```

### 4. Fazer webscraping

```bash
curl -X POST http://localhost:4567/scrape \
  -H "Content-Type: application/json" \
  -d '{
    "links": [
      "https://example.com",
      "https://news.ycombinator.com"
    ],
    "prompt": "Extrair o título principal e uma breve descrição do conteúdo"
  }'
```

## 📡 API Endpoints

### `POST /scrape`

Endpoint principal para webscraping com IA.

**Request:**
```json
{
  "links": ["https://example.com", "https://site2.com"],
  "prompt": "Extrair título, preço e descrição dos produtos"
}
```

**Response:**
```json
{
  "results": [
    {
      "url": "https://example.com",
      "data": {
        "titulo": "Produto Exemplo",
        "preco": "R$ 99,90",
        "descricao": "Descrição do produto..."
      },
      "status": "success"
    }
  ],
  "total_links": 1,
  "successful": 1,
  "failed": 0,
  "timestamp": 1697123456
}
```

### `GET /health`

Verifica se a API está funcionando.

### `GET /test-ollama`

Testa conexão com o serviço de IA.

## 🧠 Como Funciona

### 1. Limpeza de HTML
- Remove JavaScript, CSS e elementos visuais
- Elimina classes CSS grandes (>50 caracteres)
- Remove imagens, vídeos e elementos de navegação
- Mantém apenas `<div>` com conteúdo textual relevante

### 2. Processamento de IA
- Envia conteúdo limpo + prompt para modelo Llama 3.2
- IA analisa o conteúdo e extrai dados conforme solicitado
- Retorna JSON estruturado com os dados extraídos

### 3. Tratamento de Erros
- URLs inacessíveis são reportadas individualmente
- Timeouts e erros de rede são tratados graciosamente
- IA retorna estrutura consistente mesmo com dados incompletos

## 🔧 Configuração

### Variáveis de Ambiente

Você pode personalizar via docker compose.yml:

```yaml
environment:
  - OLLAMA_URL=http://ollama:11434  # URL do serviço Ollama (interno)
  - RACK_ENV=production             # Ambiente Ruby
```

### Modelos de IA Disponíveis

O sistema usa `llama3.2:1b` por padrão (modelo rápido ~1.3GB).

Para usar outros modelos, edite `lib/ollama_client.rb`:

```ruby
MODEL_NAME = 'llama3.2:3b'  # Modelo maior, mais preciso
MODEL_NAME = 'llama3.2'     # Modelo padrão
```

## 📝 Exemplos de Prompts

### E-commerce
```json
{
  "prompt": "Extrair nome do produto, preço, desconto se houver, e especificações técnicas principais"
}
```

### Notícias
```json
{
  "prompt": "Extrair título da notícia, resumo, data de publicação e autor"
}
```

### Contatos
```json
{
  "prompt": "Extrair nome da empresa, telefone, email e endereço se disponíveis"
}
```

### Dados Estruturados
```json
{
  "prompt": "Extrair lista de todos os itens/produtos mencionados com seus respectivos preços em formato de array"
}
```

## 🛠️ Scripts Disponíveis

| Script | Descrição | Quando usar |
|--------|-----------|-------------|
| `./build.sh` | Build inicial + download do modelo | **Primeira vez** ou após limpar containers |
| `./start.sh` | Iniciar sistema (rápido) | Uso normal, modelo já baixado |
| `./stop.sh` | Parar todos os serviços | Quando quiser parar o sistema |
| `./test.sh` | Testar se está funcionando | Verificar se API está ok |

## 🛠️ Desenvolvimento

### Estrutura do Projeto

```
├── app.rb                 # Aplicação Sinatra principal
├── lib/
│   ├── html_cleaner.rb   # Limpeza e processamento de HTML
│   └── ollama_client.rb  # Cliente para comunicação com IA
├── docker compose.yml    # Orquestração de containers
├── Dockerfile            # Imagem da aplicação Ruby
├── Gemfile              # Dependências Ruby
├── start.sh             # Script de inicialização
└── stop.sh              # Script para parar serviços
```

### Logs

```bash
# Ver logs da aplicação
docker compose logs -f webscraper

# Ver logs do Ollama
docker compose logs -f ollama

# Ver logs específicos
docker compose logs webscraper | grep ERROR
```

### Desenvolvimento Local

Para desenvolvimento sem Docker:

```bash
# Instalar dependências
bundle install

# Iniciar Ollama separadamente
docker run -d -p 11435:11434 ollama/ollama

# Baixar modelo
curl -X POST http://localhost:11435/api/pull \
  -H "Content-Type: application/json" \
  -d '{"name": "llama3.2:1b"}'

# Iniciar aplicação
ruby app.rb
```

## 🐛 Troubleshooting

### Ollama não inicia
```bash
# Verificar logs
docker compose logs ollama

# Verificar recursos
docker stats

# Reiniciar serviço
docker compose restart ollama
```

### Modelo não baixa
```bash
# Baixar manualmente
docker compose exec ollama ollama pull llama3.2:1b

# Verificar modelos disponíveis
curl http://localhost:11435/api/tags
```

### Webscraper falha
```bash
# Verificar conectividade
curl http://localhost:4567/health

# Ver logs detalhados
docker compose logs -f webscraper
```

## 🛑 Parar Sistema

```bash
./stop.sh
```

## 📊 Performance

- **Modelo 1B**: ~2-5 segundos por URL
- **Uso de RAM**: ~2-3GB total
- **Throughput**: ~10-20 URLs por minuto
- **Limite de HTML**: 8KB por página (para performance)

## 🔒 Considerações de Segurança

- Sistema não persiste dados sensíveis
- URLs são processadas em tempo real
- Logs podem conter URLs acessadas
- Modelo de IA roda localmente (dados não saem do sistema)