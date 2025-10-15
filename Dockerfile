FROM ruby:3.2-slim

# Instalar dependências do sistema
RUN apt-get update && apt-get install -y \
    build-essential \
    curl \
    && rm -rf /var/lib/apt/lists/*

WORKDIR /app

# Copiar Gemfile primeiro para cache de dependências
COPY Gemfile Gemfile.lock ./

# Instalar gems
RUN bundle install --without development test

# Copiar código da aplicação
COPY . .

# Criar diretório de logs
RUN mkdir -p logs

# Expor porta
EXPOSE 4567

# Comando para iniciar a aplicação
CMD ["ruby", "app.rb", "-o", "0.0.0.0"]