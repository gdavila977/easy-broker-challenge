# frozen_string_literal: true

require_relative 'easy_broker_client'
require_relative 'property'

# Script principal del challenge de EasyBroker
# Conecta con la API, obtiene todas las propiedades disponibles y muestra sus títulos

def print_separator
  puts "\n" + ('=' * 80) + "\n"
end

def print_header
  print_separator
  puts '  EASYBROKER CHALLENGE - LISTADO DE PROPIEDADES'
  print_separator
end

def print_statistics(properties)
  print_separator
  puts "ESTADISTICAS:"
  puts "   Total de propiedades obtenidas: #{properties.size}"

  valid_count = properties.count(&:valid?)
  puts "   Propiedades validas: #{valid_count}"

  # Extraer los tipos de operaciones unicos (sale, rent, etc)
  operations = properties.flat_map(&:operations).uniq
  puts "   Tipos de operaciones: #{operations.join(', ')}" unless operations.empty?

  print_separator
end

def print_property_titles(properties)
  puts "\nTITULOS DE LAS PROPIEDADES:\n\n"

  properties.each_with_index do |property, index|
    puts "#{(index + 1).to_s.rjust(4)}. #{property.title}"
  end
end

def handle_error(error)
  puts "\nERROR: #{error.message}"
  puts "\nPor favor, verifica:"
  puts "  - Tu conexion a internet"
  puts "  - Que la API key sea correcta"
  puts "  - Que la API de EasyBroker este disponible"
  puts "\nDetalles tecnicos: #{error.class}"
  exit 1
end

def main
  # API key del ambiente de staging/pruebas
  api_key = 'l7u502p8v46ba3ppgvj5y2aad50lb9'
  
  # Limitar a las primeras paginas para demo rapida
  max_pages = 2

  print_header

  puts "Conectando con la API de EasyBroker"
  puts "Obteniendo propiedades (limitado a #{max_pages} paginas para demo)...\n\n"

  client = EasyBrokerClient.new(api_key)
  
  # Obtener solo las primeras paginas para prueba rapida
  properties = []
  (1..max_pages).each do |page|
    response = client.fetch_properties_page(page)
    page_properties = response['content'].map { |data| Property.new(data) }
    properties.concat(page_properties)
    puts "Pagina #{page}/#{max_pages} procesada (#{page_properties.size} propiedades)"
    sleep(0.06) if page < max_pages
  end

  if properties.empty?
    puts "\nNo se encontraron propiedades en la API."
    exit 0
  end

  print_statistics(properties)
  print_property_titles(properties)

  print_separator
  puts "Proceso completado exitosamente"
  puts "\nNota: Para obtener TODAS las propiedades, usa: client.fetch_all_properties"
  print_separator

rescue ArgumentError => e
  puts "\nError de configuracion: #{e.message}"
  exit 1
rescue StandardError => e
  handle_error(e)
end

# Punto de entrada del script
main if __FILE__ == $PROGRAM_NAME
