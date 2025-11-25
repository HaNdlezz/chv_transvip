class TripRequestComment < ApplicationRecord
  include Attachable
  include Notificable

  belongs_to :trip_request
  belongs_to :user

  has_one_attached :foundament

  validate :acceptable_foundament
  validates :text, presence: true, allow_blank: false

  after_create -> { notify('create') }

  class << self
    def allowed_attributes
      new.attributes.keys.map(&:to_sym) + [
        :foundament
      ]
    end
  end

  def notify_to
    user.has_role?(:provider) ? trip_request.user : trip_request.trip_provider.user
  end

  def notify_message(action)
    I18n.t("notifiers.general_notifier.notification.trip_request_comments.#{action}", trip_id: trip_request_id)
  end
end
