class Driver < ApplicationRecord
  include Spreadsheetable
  belongs_to :trip_provider

  validates :email, format: { with: URI::MailTo::EMAIL_REGEXP,
    message: I18n.t('activerecord.errors.user.email_format') }
  validates :phone, format: { with: /\d[0-9]{10}\z/,
    message: I18n.t('activerecord.errors.user.phone_format') }

  default_scope -> { where(active: true) }

  class << self
    def allowed_attributes
      Driver.new.attributes.keys.map(&:to_sym)
    end

    def filter_sym
      :full_name_or_dni_or_email_or_phone_or_vehicle_brand_or_vehicle_model_or_vehicle_identification_or_vehicle_description_cont
    end
  end
end
