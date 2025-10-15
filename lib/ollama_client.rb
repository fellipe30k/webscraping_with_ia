require 'net/http'
require 'json'
require 'uri'

class OllamaClient
  BASE_URL = ENV['OLLAMA_URL'] || 'http://localhost:11435'
  MODEL_NAME = 'llama3.2:1b'  # Modelo rápido de 2B parameters
  
  def self.test_connection
    uri = URI("#{BASE_URL}/api/tags")
    response = Net::HTTP.get_response(uri)
    
    if response.code == '200'
      data = JSON.parse(response.body)
      {
        status: 'connected',
        models: data['models']&.map { |m| m['name'] } || []
      }
    else
      raise "Ollama not available: #{response.code}"
    end
  end

  def self.extract_data(cleaned_html_data, user_prompt)
    # Preparar prompt para IA
    content_blocks = cleaned_html_data[:content_blocks] || []
    
    if content_blocks.empty?
      return { error: 'No content found in HTML' }
    end
    
    # Concatenar todo o conteúdo dos blocos
    full_content = content_blocks.map { |block| block[:content] }.join("\n\n")
    
    # Limitar tamanho do conteúdo para não sobrecarregar a IA
    if full_content.length > 8000
      full_content = full_content[0..8000] + "...[content truncated]"
    end
    
    # Criar prompt estruturado
    system_prompt = build_system_prompt
    formatted_prompt = build_user_prompt(full_content, user_prompt)
    
    # Fazer requisição para Ollama
    ollama_response = call_ollama(system_prompt, formatted_prompt)
    
    # Parse da resposta JSON
    parse_ai_response(ollama_response)
  end

  private

  def self.build_system_prompt
    <<~PROMPT
      Você é um assistente especializado em extrair dados estruturados de conteúdo web.
      
      Seu trabalho é:
      1. Analisar o conteúdo HTML fornecido
      2. Seguir exatamente as instruções do usuário sobre quais dados extrair
      3. Retornar APENAS um JSON válido com os dados solicitados
      4. Se não encontrar os dados solicitados, retornar um JSON com campos vazios ou null
      
      IMPORTANTE:
      - Retorne APENAS JSON válido, sem explicações ou texto adicional
      - Use nomes de campos descritivos em inglês
      - Se houver múltiplos itens, use um array
      - Se não encontrar dados, retorne campos com null ou arrays vazios
      
      Exemplo de resposta:
      {
        "title": "Título extraído",
        "price": "R$ 99,90",
        "description": "Descrição do produto",
        "items": []
      }
    PROMPT
  end

  def self.build_user_prompt(content, user_prompt)
    <<~PROMPT
      CONTEÚDO PARA ANÁLISE:
      #{content}
      
      INSTRUÇÕES DO USUÁRIO:
      #{user_prompt}
      
      Retorne apenas JSON válido com os dados solicitados:
    PROMPT
  end

  def self.call_ollama(system_prompt, user_prompt)
    uri = URI("#{BASE_URL}/api/generate")
    
    request_body = {
      model: MODEL_NAME,
      prompt: user_prompt,
      system: system_prompt,
      stream: false,
      options: {
        temperature: 0.1,
        top_p: 0.9,
        max_tokens: 1000
      }
    }
    
    http = Net::HTTP.new(uri.host, uri.port)
    http.open_timeout = 30
    http.read_timeout = 120
    
    request = Net::HTTP::Post.new(uri)
    request['Content-Type'] = 'application/json'
    request.body = request_body.to_json
    
    response = http.request(request)
    
    if response.code == '200'
      data = JSON.parse(response.body)
      data['response']
    else
      raise "Ollama API error: #{response.code} - #{response.body}"
    end
  rescue => e
    raise "Failed to call Ollama: #{e.message}"
  end

  def self.parse_ai_response(raw_response)
    # Tentar extrair JSON da resposta
    # A IA pode retornar texto adicional, então vamos procurar pelo JSON
    
    # Primeiro, tentar parse direto
    begin
      return JSON.parse(raw_response.strip)
    rescue JSON::ParserError
      # Se falhar, tentar encontrar JSON no texto
    end
    
    # Procurar por JSON entre chaves
    json_match = raw_response.match(/\{.*\}/m)
    if json_match
      begin
        return JSON.parse(json_match[0])
      rescue JSON::ParserError
        # Continuar para fallback
      end
    end
    
    # Fallback: retornar resposta bruta se não conseguir extrair JSON
    {
      raw_response: raw_response,
      extracted_data: nil,
      parsing_error: "Could not parse JSON from AI response"
    }
  end

  # Método para baixar modelo se não existir
  def self.pull_model
    uri = URI("#{BASE_URL}/api/pull")
    
    request_body = {
      name: MODEL_NAME
    }
    
    http = Net::HTTP.new(uri.host, uri.port)
    http.open_timeout = 30
    http.read_timeout = 600  # 10 minutos para download
    
    request = Net::HTTP::Post.new(uri)
    request['Content-Type'] = 'application/json'
    request.body = request_body.to_json
    
    response = http.request(request)
    
    if response.code == '200'
      puts "Model #{MODEL_NAME} downloaded successfully"
      true
    else
      puts "Failed to download model: #{response.code} - #{response.body}"
      false
    end
  rescue => e
    puts "Error downloading model: #{e.message}"
    false
  end
end