class TripProvider < ApplicationRecord
  include Spreadsheetable

  has_many :drivers
  has_one :user
  has_many :trip_requests
  validates :name, presence: true
  validates :contact_email, format: { with: URI::MailTo::EMAIL_REGEXP,
    message: I18n.t('activerecord.errors.user.email_format') }
  validates :contact_phone, format: { with: /\d[0-9]{10}\z/,
    message: I18n.t('activerecord.errors.user.phone_format') }

  default_scope -> { where(active: true) }

  class << self
    def allowed_attributes
      TripProvider.new.attributes.keys.map(&:to_sym)
    end

    def filter_sym
      :name_or_description_or_contact_name_or_contact_phone_or_contact_email_cont
    end
  end
end
