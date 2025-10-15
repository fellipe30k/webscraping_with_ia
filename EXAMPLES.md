# Exemplos de Uso - Webscraping com IA

## Exemplo 1: E-commerce - Extrair produtos

```bash
curl -X POST http://localhost:4567/scrape \
  -H "Content-Type: application/json" \
  -d '{
    "links": [
      "https://mercadolivre.com.br/produto-exemplo",
      "https://amazon.com.br/produto-exemplo"
    ],
    "prompt": "Extrair: nome do produto, preço atual, preço original se houver desconto, avaliação em estrelas, e descrição resumida"
  }'
```

**Resposta esperada:**
```json
{
  "results": [
    {
      "url": "https://mercadolivre.com.br/produto-exemplo",
      "data": {
        "nome": "Smartphone Samsung Galaxy",
        "preco_atual": "R$ 899,00",
        "preco_original": "R$ 1.199,00",
        "avaliacao": "4.5 estrelas",
        "descricao": "Smartphone com tela de 6.1 polegadas..."
      },
      "status": "success"
    }
  ]
}
```

## Exemplo 2: Notícias - Extrair informações

```bash
curl -X POST http://localhost:4567/scrape \
  -H "Content-Type: application/json" \
  -d '{
    "links": [
      "https://g1.globo.com/tecnologia/noticia/...",
      "https://folha.uol.com.br/mercado/..."
    ],
    "prompt": "Extrair: título da notícia, subtítulo ou resumo, data de publicação, autor, e categoria da notícia"
  }'
```

## Exemplo 3: Imóveis - Dados estruturados

```bash
curl -X POST http://localhost:4567/scrape \
  -H "Content-Type: application/json" \
  -d '{
    "links": [
      "https://zapimoveis.com.br/imovel/...",
      "https://vivareal.com.br/imovel/..."
    ],
    "prompt": "Extrair: tipo do imóvel (casa/apartamento), preço, área em m², número de quartos, número de banheiros, endereço ou bairro, e características especiais como piscina ou garagem"
  }'
```

## Exemplo 4: Restaurantes - Cardápio

```bash
curl -X POST http://localhost:4567/scrape \
  -H "Content-Type: application/json" \
  -d '{
    "links": ["https://ifood.com.br/restaurante/..."],
    "prompt": "Extrair lista de pratos do cardápio com nome, descrição e preço. Retornar como array de objetos"
  }'
```

## Exemplo 5: Vagas de emprego

```bash
curl -X POST http://localhost:4567/scrape \
  -H "Content-Type: application/json" \
  -d '{
    "links": [
      "https://linkedin.com/jobs/view/...",
      "https://catho.com.br/vagas/..."
    ],
    "prompt": "Extrair: título da vaga, empresa, localização, tipo de contrato (CLT/PJ), salário se informado, requisitos principais, e benefícios oferecidos"
  }'
```

## Exemplo 6: Múltiplas páginas - Comparação de preços

```bash
curl -X POST http://localhost:4567/scrape \
  -H "Content-Type: application/json" \
  -d '{
    "links": [
      "https://site1.com/produto",
      "https://site2.com/produto", 
      "https://site3.com/produto"
    ],
    "prompt": "Para cada site, extrair apenas: nome da loja, preço do produto, se tem frete grátis, e prazo de entrega"
  }'
```

## Exemplo 7: Contatos empresariais

```bash
curl -X POST http://localhost:4567/scrape \
  -H "Content-Type: application/json" \
  -d '{
    "links": ["https://empresa.com.br/contato"],
    "prompt": "Extrair informações de contato: telefone, email, endereço completo, horário de funcionamento, e redes sociais se disponíveis"
  }'
```

## Exemplo 8: Dados financeiros

```bash
curl -X POST http://localhost:4567/scrape \
  -H "Content-Type: application/json" \
  -d '{
    "links": ["https://fundamentus.com.br/detalhes.php?papel=PETR4"],
    "prompt": "Extrair indicadores financeiros: preço atual da ação, P/L, dividend yield, valor patrimonial, e variação no dia"
  }'
```

## Dicas para Prompts Eficazes

### ✅ Boas práticas:
- Sea específico sobre quais dados quer
- Use palavras-chave que provavelmente aparecem na página
- Peça formato JSON estruturado
- Mencione se quer arrays para múltiplos itens

### ❌ Evitar:
- Prompts muito vagos como "extrair tudo"
- Pedir dados que não existem na página
- Prompts muito longos (>500 caracteres)

### 🎯 Prompts otimizados:

**Para listas:**
```
"Extrair todos os produtos como array de objetos com nome, preço e descrição"
```

**Para dados específicos:**
```
"Extrair apenas: título, preço, e se está em promoção (sim/não)"
```

**Para dados condicionais:**
```
"Extrair preço atual e preço original apenas se houver desconto, senão retornar null para preço original"
```