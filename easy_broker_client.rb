# frozen_string_literal: true

require 'net/http'
require 'json'
require 'uri'
require_relative 'property'

# Cliente HTTP para consumir el API de EasyBroker
# Maneja autenticacion, paginacion automatica y rate limiting
class EasyBrokerClient
  BASE_URL = 'https://api.stagingeb.com/v1'
  PROPERTIES_ENDPOINT = '/properties'
  DEFAULT_PAGE_SIZE = 20
  REQUEST_TIMEOUT = 30
  RATE_LIMIT_DELAY = 0.06 # 60ms entre requests para respetar el limite de 20 req/s

  def initialize(api_key)
    raise ArgumentError, 'API key no puede estar vacio' if api_key.nil? || api_key.empty?

    @api_key = api_key
    @base_uri = URI(BASE_URL)
  end

  # Obtiene todas las propiedades manejando la paginacion automaticamente
  # Respeta el rate limit agregando delays entre requests
  def fetch_all_properties
    all_properties = []
    current_page = 1
    total_pages = 1

    while current_page <= total_pages
      response_data = fetch_properties_page(current_page)

      properties = response_data['content'].map { |prop_data| Property.new(prop_data) }
      all_properties.concat(properties)

      pagination = response_data['pagination']
      total_pages = pagination['total'] if pagination
      current_page += 1

      puts "Pagina #{current_page - 1}/#{total_pages} procesada (#{properties.size} propiedades)"

      # Delay para no exceder el rate limit
      sleep(RATE_LIMIT_DELAY) if current_page <= total_pages
    end

    all_properties
  rescue StandardError => e
    raise StandardError, "Error al obtener propiedades: #{e.message}"
  end

  def fetch_properties_page(page = 1, limit = DEFAULT_PAGE_SIZE)
    uri = build_uri(PROPERTIES_ENDPOINT, page: page, limit: limit)
    request = build_request(uri)

    response = execute_request(uri, request)
    parse_response(response)
  end

  private

  def build_uri(endpoint, params = {})
    uri = URI("#{BASE_URL}#{endpoint}")
    uri.query = URI.encode_www_form(params) unless params.empty?
    uri
  end

  def build_request(uri)
    request = Net::HTTP::Get.new(uri)
    request['X-Authorization'] = @api_key
    request['Content-Type'] = 'application/json'
    request['Accept'] = 'application/json'
    request
  end

  def execute_request(uri, request)
    Net::HTTP.start(uri.hostname, uri.port,
                    use_ssl: uri.scheme == 'https',
                    read_timeout: REQUEST_TIMEOUT,
                    open_timeout: REQUEST_TIMEOUT) do |http|
      http.request(request)
    end
  rescue StandardError => e
    raise StandardError, "Error de conexion: #{e.message}"
  end

  def parse_response(response)
    unless response.is_a?(Net::HTTPSuccess)
      raise StandardError, "Error HTTP #{response.code}: #{response.message}"
    end

    JSON.parse(response.body)
  rescue JSON::ParserError => e
    raise StandardError, "Error al parsear respuesta JSON: #{e.message}"
  end
end
