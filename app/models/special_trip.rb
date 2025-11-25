class SpecialTrip < ApplicationRecord
  belongs_to :trip_request
  belongs_to :address, optional: true
  has_paper_trail

  enum vehicle: { car: 0, van: 1 }
  enum service: { simple: 0, airport: 1, short: 2, long: 3 }

  accepts_nested_attributes_for :address

  class << self
    def allowed_attributes
      SpecialTrip.new.attributes.keys.map(&:to_sym) + [
        address_attributes: Address.allowed_attributes
      ]
    end

    def translated_enum(enum_name)
      send(enum_name).map do |obj|
        [ I18n.t("activerecord.attributes.special_trip.#{enum_name}.#{obj[0]}"),
          obj[0],
          obj[1]
        ]
      end
    end

    %w[vehicles services].each do |method_name|
      define_method "translated_#{method_name}" do
        public_send('translated_enum', method_name)
      end
    end
  end
end
