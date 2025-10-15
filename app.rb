require 'sinatra'
require 'json'
require 'nokogiri'
require 'net/http'
require 'uri'
require 'zlib'
require 'stringio'
require_relative 'lib/html_cleaner'
require_relative 'lib/ollama_client'

set :port, 4567
set :bind, '0.0.0.0'

# Configurar logging
configure do
  enable :logging
  file = File.new("logs/sinatra.log", 'a+')
  file.sync = true
  use Rack::CommonLogger, file
end

# Endpoint de saúde
get '/health' do
  content_type :json
  { status: 'ok', timestamp: Time.now.to_i }.to_json
end

# Endpoint principal para webscraping
post '/scrape' do
  content_type :json
  
  begin
    # Parse do JSON recebido
    request_data = JSON.parse(request.body.read)
    links = request_data['links']
    prompt = request_data['prompt']
    
    # Validação dos parâmetros
    unless links && links.is_a?(Array) && !links.empty?
      halt 400, { error: 'Links array is required and cannot be empty' }.to_json
    end
    
    unless prompt && !prompt.strip.empty?
      halt 400, { error: 'Prompt is required and cannot be empty' }.to_json
    end
    
    logger.info "Processing #{links.length} links with prompt: #{prompt[0..100]}..."
    
    # Processar cada link
    scraped_data = []
    
    links.each_with_index do |link, index|
      begin
        logger.info "Processing link #{index + 1}/#{links.length}: #{link}"
        
        # Baixar HTML
        html_content = fetch_html(link)
        
        # Limpar HTML
        cleaned_html = HtmlCleaner.clean(html_content)
        
        # Enviar para IA
        ai_response = OllamaClient.extract_data(cleaned_html, prompt)
        
        scraped_data << {
          url: link,
          data: ai_response,
          status: 'success'
        }
        
      rescue => e
        logger.error "Error processing link #{link}: #{e.message}"
        scraped_data << {
          url: link,
          error: e.message,
          status: 'error'
        }
      end
    end
    
    # Retornar resultado
    {
      results: scraped_data,
      total_links: links.length,
      successful: scraped_data.count { |r| r[:status] == 'success' },
      failed: scraped_data.count { |r| r[:status] == 'error' },
      timestamp: Time.now.to_i
    }.to_json
    
  rescue JSON::ParserError
    halt 400, { error: 'Invalid JSON format' }.to_json
  rescue => e
    logger.error "General error: #{e.message}"
    halt 500, { error: 'Internal server error', details: e.message }.to_json
  end
end

# Método para buscar HTML de uma URL
def fetch_html(url)
  uri = URI.parse(url)
  
  # Configurar timeout e headers
  http = Net::HTTP.new(uri.host, uri.port)
  http.use_ssl = (uri.scheme == 'https')
  http.open_timeout = 10
  http.read_timeout = 30
  
  request = Net::HTTP::Get.new(uri)
  request['User-Agent'] = 'Mozilla/5.0 (Linux; Ubuntu) Webscraper/1.0'
  request['Accept'] = 'text/html,application/xhtml+xml,application/xml;q=0.9,*/*;q=0.8'
  request['Accept-Language'] = 'en-US,en;q=0.5'
  request['Accept-Encoding'] = 'gzip, deflate'
  request['Connection'] = 'keep-alive'
  
  response = http.request(request)
  
  case response.code.to_i
  when 200
    # Decodificar gzip se necessário
    if response['content-encoding'] == 'gzip'
      response.body = Zlib::GzipReader.new(StringIO.new(response.body)).read
    end
    response.body
  when 301, 302, 303, 307, 308
    # Seguir redirecionamentos
    new_url = response['location']
    raise "Too many redirects" if @redirect_count && @redirect_count > 5
    @redirect_count = (@redirect_count || 0) + 1
    fetch_html(new_url)
  else
    raise "HTTP Error: #{response.code} - #{response.message}"
  end
rescue => e
  raise "Failed to fetch URL #{url}: #{e.message}"
end

# Endpoint para testar conexão com Ollama
get '/test-ollama' do
  content_type :json
  
  begin
    result = OllamaClient.test_connection
    { status: 'success', ollama: result }.to_json
  rescue => e
    { status: 'error', error: e.message }.to_json
  end
end

# Inicializar aplicação
configure do
  puts "Webscraper API started on port 4567"
  puts "Ollama URL: #{ENV['OLLAMA_URL'] || 'http://localhost:11435'}"
end