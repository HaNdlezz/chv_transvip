class Address < ApplicationRecord
  include Spreadsheetable
  belongs_to :commune
  belongs_to :passenger, optional: true
  # has_many :trip_requests, dependent: :destroy

  enum kind: { principal: 0, secondary: 1 }

  validate :address_by_passenger_limit
  class << self
    def allowed_attributes
      Address.new.attributes.keys.map(&:to_sym)
    end

    def translated_kinds
      kinds.map do |obj|
        [ I18n.t("activerecord.attributes.address.kinds.#{obj[0]}"),
          obj[0],
          obj[1]
        ]
      end
    end

    def normalizer(str)
      number = str&.strip.gsub(/\s/, '').split(/\D+/).find { |w| !w.blank? }&.strip || ''
      street = str&.split(number).find { |w| !w.blank? }&.strip || ''
      complement = str&.gsub(number, '')&.gsub(street, '')&.strip || ''
      commune = Commune.all.find { |commune| complement.downcase.include?(commune.name.downcase) } unless complement.blank?
      commune ||= Commune.all.find { |commune| street.downcase.include?(commune.name.downcase) } unless street.blank?
      {
        street: street,
        number: number,
        complement: complement,
        commune_id: commune&.id || Commune.first.id
      }
    end
  end

  def full_address
    "#{street_with_number} #{commune.name}"
  end

  def street_with_number
    "#{street} #{number}"
  end

  def passenger_name
    passenger.full_name
  end

  def translated_kind
    kind ? I18n.t("activerecord.attributes.address.kinds.#{kind}") : ''
  end

  def address_by_passenger_limit
    errors.add(:base, :too_many_addresses) if passenger && passenger.addresses.count >= Passenger::MAX_ADDRESSES_PER_PASSENGER
  end
end
