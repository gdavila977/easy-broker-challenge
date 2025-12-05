# frozen_string_literal: true

require 'minitest/autorun'
require_relative 'property'
require_relative 'easy_broker_client'

# Tests unitarios para Property y EasyBrokerClient
class TestProperty < Minitest::Test
  def setup
    @valid_attributes = {
      'public_id' => 'EB-C1234',
      'title' => 'Casa en Polanco',
      'operations' => %w[sale rent],
      'bedrooms' => 3,
      'bathrooms' => 2,
      'parking_spaces' => 2,
      'location' => 'Polanco, CDMX',
      'property_type' => 'Casa'
    }
  end

  def test_property_initialization_with_valid_attributes
    property = Property.new(@valid_attributes)

    assert_equal 'EB-C1234', property.public_id
    assert_equal 'Casa en Polanco', property.title
    assert_equal %w[sale rent], property.operations
    assert_equal 3, property.bedrooms
    assert_equal 2, property.bathrooms
  end

  def test_property_initialization_with_empty_hash
    property = Property.new

    assert_nil property.public_id
    assert_nil property.title
    assert_equal [], property.operations
  end

  def test_property_valid_with_required_fields
    property = Property.new(@valid_attributes)
    assert property.valid?, 'La propiedad deberia ser valida'
  end

  def test_property_invalid_without_public_id
    attributes = @valid_attributes.dup
    attributes['public_id'] = nil
    property = Property.new(attributes)

    refute property.valid?, 'La propiedad no deberia ser valida sin public_id'
  end

  def test_property_invalid_without_title
    attributes = @valid_attributes.dup
    attributes['title'] = ''
    property = Property.new(attributes)

    refute property.valid?, 'La propiedad no deberia ser valida sin title'
  end

  def test_property_to_s_returns_formatted_string
    property = Property.new(@valid_attributes)
    expected = 'Property: Casa en Polanco (ID: EB-C1234)'

    assert_equal expected, property.to_s
  end

  def test_property_to_h_returns_hash_representation
    property = Property.new(@valid_attributes)
    hash = property.to_h

    assert_instance_of Hash, hash
    assert_equal 'EB-C1234', hash[:public_id]
    assert_equal 'Casa en Polanco', hash[:title]
  end
end

class TestEasyBrokerClient < Minitest::Test
  def test_client_initialization_with_valid_api_key
    client = EasyBrokerClient.new('test_api_key_123')
    assert_instance_of EasyBrokerClient, client
  end

  def test_client_initialization_raises_error_with_nil_api_key
    error = assert_raises(ArgumentError) do
      EasyBrokerClient.new(nil)
    end

    assert_match(/API key no puede estar vacio/, error.message)
  end

  def test_client_initialization_raises_error_with_empty_api_key
    error = assert_raises(ArgumentError) do
      EasyBrokerClient.new('')
    end

    assert_match(/API key no puede estar vacio/, error.message)
  end

  def test_client_constants_are_defined
    assert_equal 'https://api.stagingeb.com/v1', EasyBrokerClient::BASE_URL
    assert_equal '/properties', EasyBrokerClient::PROPERTIES_ENDPOINT
    assert_equal 20, EasyBrokerClient::DEFAULT_PAGE_SIZE
  end
end

# Tests de integracion con el API real
# Deshabilitados por default para evitar rate limiting
class TestEasyBrokerIntegration < Minitest::Test
  SKIP_INTEGRATION_TESTS = true

  def setup
    skip 'Tests de integracion deshabilitados (cambiar SKIP_INTEGRATION_TESTS)' if SKIP_INTEGRATION_TESTS
    @api_key = 'l7u502p8v46ba3ppgvj5y2aad50lb9'
    @client = EasyBrokerClient.new(@api_key)
  end

  def test_fetch_properties_page_returns_valid_data
    response = @client.fetch_properties_page(1, 5)

    assert_instance_of Hash, response
    assert response.key?('content'), 'La respuesta debe contener "content"'
    assert response.key?('pagination'), 'La respuesta debe contener "pagination"'
    assert_instance_of Array, response['content']
  end

  def test_fetch_properties_page_returns_property_objects
    response = @client.fetch_properties_page(1, 3)
    properties = response['content'].map { |data| Property.new(data) }

    assert properties.all? { |p| p.is_a?(Property) }
    assert properties.all?(&:valid?), 'Todas las propiedades deberian ser validas'
  end

  def test_fetch_all_properties_returns_array
    # Advertencia: este test hace muchas peticiones y puede causar rate limiting
    properties = @client.fetch_all_properties

    assert_instance_of Array, properties
    assert properties.all? { |p| p.is_a?(Property) }
    refute_empty properties, 'Deberia haber al menos una propiedad'
  end
end
