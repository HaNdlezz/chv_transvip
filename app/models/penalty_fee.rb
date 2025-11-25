class PenaltyFee < ApplicationRecord
  include Notificable

  belongs_to :trip_request
  belongs_to :user

  enum source: { provider: 0, chv: 1 }
  enum state: { not_applied: 0, accepted: 1, rejected: 2 }
  enum reason: { default: 0, default_2: 1, default_3: 2 }

  validates :amount, comparison: { greater_than: 0.0 }

  before_save :check_assignable_amount, if: -> { amount == 1.0 }
  after_create -> { notify('create') }
  after_update -> { notify('update') }

  class << self
    def allowed_attributes
      super + []
    end

    def translate_deep_reasons(type = 'pickup', source = 'chv')
      I18n.t("activerecord.attributes.#{self.to_s.underscore}.reason_by_combined.#{type}.#{source}").map do |key, attr|
        [ attr,
          key
        ]
      end
    end
  end

  def translated_reason
    source = user.has_role?(:provider) ? :provider : :chv
    I18n.t("activerecord.attributes.#{self.class.to_s.underscore}.reason_by_combined.#{trip_request.trip_type}.#{source}.#{reason}")
  end

  private

  def check_assignable_amount
    self.amount = find_penalty_amount
  end

  def find_penalty_amount
    return 0.0 unless trip_request.address.commune

    fee = TransportFee.find_by(commune_id: trip_request.address.commune.id)
    return self.amount unless fee

    trip_request.special_trip && trip_request.special_trip.companions&.to_i > 1 ? fee.multi_fee : fee.single_fee
  end

  def notify_to
    user.has_role?(:provider) ? trip_request.user : trip_request.trip_provider.user
  end
  
  def notify_message(action = 'create')
    I18n.t("notifiers.general_notifier.notification.penalty_fees.#{action}", trip_id: trip_request_id)
  end
end
