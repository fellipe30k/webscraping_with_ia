require 'nokogiri'

class HtmlCleaner
  # Tags que devem ser completamente removidas
  REMOVE_TAGS = %w[
    script style noscript meta link head title
    iframe embed object applet
    img picture svg canvas video audio
    nav header footer aside
    form input button textarea select option
    comment
  ].freeze

  # Atributos que devem ser removidos
  REMOVE_ATTRIBUTES = %w[
    style onclick onload onchange onsubmit onfocus onblur
    data-* aria-* ng-* v-* @* :*
    id class
  ].freeze

  # Classes que quando muito grandes (>50 caracteres) indicam elementos desnecessários
  LARGE_CLASS_THRESHOLD = 50

  def self.clean(html_content)
    # Parse do HTML
    doc = Nokogiri::HTML(html_content)
    
    # Remover tags desnecessárias
    remove_unwanted_tags(doc)
    
    # Remover elementos com classes muito grandes
    remove_large_class_elements(doc)
    
    # Limpar atributos
    clean_attributes(doc)
    
    # Remover elementos vazios
    remove_empty_elements(doc)
    
    # Simplificar estrutura, mantendo apenas divs com conteúdo
    simplify_structure(doc)
    
    # Retornar HTML limpo
    extract_clean_content(doc)
  end

  private

  def self.remove_unwanted_tags(doc)
    REMOVE_TAGS.each do |tag|
      doc.css(tag).remove
    end
    
    # Remover comentários
    doc.xpath('//comment()').remove
  end

  def self.remove_large_class_elements(doc)
    doc.css('[class]').each do |element|
      class_attr = element['class']
      if class_attr && class_attr.length > LARGE_CLASS_THRESHOLD
        element.remove
      end
    end
  end

  def self.clean_attributes(doc)
    doc.css('*').each do |element|
      element.attributes.each do |name, attr|
        # Remover atributos específicos
        should_remove = REMOVE_ATTRIBUTES.any? do |pattern|
          if pattern.include?('*')
            name.match?(Regexp.new(pattern.gsub('*', '.*')))
          else
            name == pattern
          end
        end
        
        element.remove_attribute(name) if should_remove
      end
    end
  end

  def self.remove_empty_elements(doc)
    # Remover elementos que não têm texto nem elementos filhos relevantes
    loop do
      removed_any = false
      
      doc.css('*').each do |element|
        # Pular elementos que têm conteúdo de texto
        next if element.text.strip.length > 0
        
        # Pular elementos que têm filhos com conteúdo
        next if element.css('*').any? { |child| child.text.strip.length > 0 }
        
        # Remover elemento vazio
        element.remove
        removed_any = true
      end
      
      break unless removed_any
    end
  end

  def self.simplify_structure(doc)
    # Converter muitas tags para divs simples, mantendo apenas estrutura de conteúdo
    %w[section article main aside header footer p span h1 h2 h3 h4 h5 h6].each do |tag|
      doc.css(tag).each do |element|
        element.name = 'div' if element.text.strip.length > 0
      end
    end
    
    # Remover divs aninhadas desnecessárias
    doc.css('div').each do |div|
      # Se div tem apenas um filho div, mesclar
      children = div.children.select { |child| child.element? }
      if children.length == 1 && children.first.name == 'div'
        child_div = children.first
        div.inner_html = child_div.inner_html
      end
    end
  end

  def self.extract_clean_content(doc)
    # Extrair apenas o body ou conteúdo principal
    body = doc.at_css('body') || doc
    
    # Coletar todas as divs com conteúdo relevante
    content_divs = []
    
    body.css('div').each do |div|
      text_content = div.text.strip
      
      # Só incluir divs que têm texto substancial (mais de 20 caracteres)
      if text_content.length > 20
        # Verificar se não é uma div pai que contém outras divs com conteúdo
        child_divs = div.css('div')
        if child_divs.empty? || child_divs.all? { |child| child.text.strip.length < 20 }
          content_divs << {
            content: text_content,
            html: div.to_html
          }
        end
      end
    end
    
    # Se não encontrou divs relevantes, tentar pegar qualquer texto
    if content_divs.empty?
      all_text = body.text.strip
      if all_text.length > 50
        content_divs << {
          content: all_text,
          html: "<div>#{all_text}</div>"
        }
      end
    end
    
    # Retornar estrutura simplificada
    {
      content_blocks: content_divs,
      total_blocks: content_divs.length,
      total_characters: content_divs.sum { |block| block[:content].length }
    }
  end
end