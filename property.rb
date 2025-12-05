# frozen_string_literal: true

# Modelo que representa una propiedad de EasyBroker
# Encapsula los datos que vienen del API y proporciona metodos
# para validacion y conversion
class Property
  # Solo lectura para mantener inmutabilidad
  attr_reader :public_id, :title, :operations, :bedrooms, :bathrooms,
              :parking_spaces, :location, :property_type

  def initialize(attributes = {})
    @public_id = attributes['public_id']
    @title = attributes['title']
    @operations = attributes['operations'] || []
    @bedrooms = attributes['bedrooms']
    @bathrooms = attributes['bathrooms']
    @parking_spaces = attributes['parking_spaces']
    @location = attributes['location']
    @property_type = attributes['property_type']
  end

  # Valida que tenga los campos minimos requeridos
  def valid?
    !@public_id.nil? && !@public_id.empty? && !@title.nil? && !@title.empty?
  end

  def to_s
    "Property: #{@title} (ID: #{@public_id})"
  end

  def to_h
    {
      public_id: @public_id,
      title: @title,
      operations: @operations,
      bedrooms: @bedrooms,
      bathrooms: @bathrooms,
      parking_spaces: @parking_spaces,
      location: @location,
      property_type: @property_type
    }
  end
end
