class Passenger < ApplicationRecord
  include Spreadsheetable
  # MAX_ADDRESSES_PER_PASSENGER = 2.freeze
  MAX_ADDRESSES_PER_PASSENGER = 9999.freeze

  has_many :addresses, dependent: :destroy
  has_many :trip_requests, dependent: :destroy
  belongs_to :user, optional: true
  belongs_to :business_area, optional: true
  validates_length_of :addresses, maximum: MAX_ADDRESSES_PER_PASSENGER
  # validates :email, format: { with: URI::MailTo::EMAIL_REGEXP,
  #   message: I18n.t('activerecord.errors.user.email_format') }
  validates :phone, format: { with: /\d[0-9]{10}\z/,
    message: I18n.t('activerecord.errors.user.phone_format') }

  enum gender: { female: 0, male: 1 }

  accepts_nested_attributes_for :addresses

  default_scope -> { where(active: true) }

  class << self
    def allowed_attributes
      Passenger.new.attributes.keys.map(&:to_sym) + [
        addresses_attributes: Address.allowed_attributes
      ]
    end

    def filter_sym
      :full_name_or_dni_or_phone_or_email_or_boss_identifier_cont
    end

    def translated_genders
      genders.map do |obj|
        [ I18n.t("models.passengers.genders.#{obj[0]}"),
          obj[0],
          obj[1]
        ]
      end
    end

    def sync
      Rake::Task['chv_sync:employee_extractor'].invoke
    end

    handle_asynchronously :sync

    def register_address(address_attributes, passenger_id)
      return if address_attributes.blank? || passenger_id.blank?

      passenger = Passenger.find_by(id: passenger_id)
      return unless passenger

      passenger.addresses.create(address_attributes)
    end
  end

  def has_address?(address)
    return unless address

    address_candidate = address.downcase.gsub(/[[:space:]]+/, "")
    addresses.select do |add|
      add.full_address.downcase.gsub(/[[:space:]]+/, "") == address_candidate
    end.sample
  end

  def has_address_into_build?(params)
    address = addresses.find_by(params[:address])
    address ||= addresses.create(params[:address].merge(
      commune_id: Commune.where('LOWER(name) = ?', params[:commune]&.downcase).first&.id || Commune.first&.id
    ))
    address
  end

  def capitalized_name
    full_name.gsub(/\S+/, &:capitalize)
  end

  def translated_gender
    gender ? I18n.t("models.passengers.genders.#{gender}") : ''
  end
  
  def translated_active
    active ? I18n.t("activerecord.attributes.passenger.actives.#{active}") : ''
  end
  
  def translated_external
    external ? I18n.t("activerecord.attributes.passenger.externals.#{external}") : ''
  end

  def shortened_name
    splitted = capitalized_name.split(" ")
    splitted.map!.with_index do |str, index|
      if index.zero?
        str.capitalize
      else
        "#{str[0].upcase}."
      end
    end
    first_mame = splitted[0]
    splitted.delete(first_mame)
    "#{first_mame} #{splitted.join("")}"
  end
end
