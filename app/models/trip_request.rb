class TripRequest < ApplicationRecord
  include MassUploadable
  include MassUpdateable
  include Notificable

  belongs_to :passenger
  belongs_to :address
  belongs_to :cost_center
  belongs_to :trip_provider
  belongs_to :user
  belongs_to :driver, optional: true
  belongs_to :mass_upload, optional: true
  has_many   :trip_request_comments, dependent: :destroy
  has_many   :penalty_fees, dependent: :destroy
  has_one    :special_trip
  attr_accessor :current_user

  has_paper_trail
  enum trip_type: { pickup: 0, delivery: 1 }
  enum state: { created: 0, approved: 1, rejected: 2, suspended: 3, penalty: 4 }
  # enum penalty_fee_status: { not_applied: 0, accepted: 1, not_accepted: 2, applied: 3 }
  # enum penalty_fee_status: { not_applied: 0, accepted: 1, not_accepted: 2 }

  paginates_per 20

  # validate :address_belongs_to_passenger # commented while address count and relation with passenger is open
  # validates :contact_email, format: { with: URI::MailTo::EMAIL_REGEXP,
  #   message: I18n.t('activerecord.errors.user.email_format') }
  validates :contact_phone, format: { with: /\d[0-9]{10}\z/,
    message: I18n.t('activerecord.errors.user.phone_format') }
  validates_presence_of %i[scheduled_time contact_phone trip_type]

  before_save :validate_trip_to_past, if: :will_save_change_to_arrival_time?
  before_save :default_status
  after_save :update_driver_notification, if: :saved_change_to_driver_id?
  after_save :update_state_notification, if: :saved_change_to_state?
  after_create :send_notification
  after_create :provider_created
  # after_create -> { notify('create') }
  after_create -> { notify('after_working_hours') if after_working_hours? }
  after_update -> { notify('update') }

  accepts_nested_attributes_for :address
  accepts_nested_attributes_for :special_trip
  accepts_nested_attributes_for :trip_request_comments
  accepts_nested_attributes_for :penalty_fees

  # ransacker :state, formatter: proc { |v| v.states } do |parent|
  #   parent.table[:state]
  # end
  # ransacker :trip_type, formatter: proc { |v| v.trip_types } do |parent|
  #   parent.table[:trip_type]
  # end
  # ransacker :state, formatter: proc {|v| states[v]}
  # ransacker :trip_type, formatter: proc {|v| trip_types[v]}

  class << self
    def allowed_attributes
      TripRequest.new.attributes.keys.map(&:to_sym) + [
        address_attributes: Address.allowed_attributes,
        special_trip_attributes: SpecialTrip.allowed_attributes,
        trip_request_comments_attributes: TripRequestComment.allowed_attributes,
        penalty_fees_attributes: PenaltyFee.allowed_attributes,
      ]
    end

    def filter_sym
      :passenger_full_name_or_passenger_dni_or_contact_email_or_contact_phone_or_cost_center_name_or_address_commune_name_cont
    end

    def notify_time_threshold_trip_requests_batch(trip_provider, file_path = '', date = '')
      TripRequestMailer.time_threshold_batch(trip_provider, file_path, date).deliver_now
    end
    
    def mass_update(trip_requests, params)
      selected_by_checks = params["trip_request"].select{|w| w["selected"]}.map{|w| w["id"]}
      trip_requests = trip_requests.where(id: selected_by_checks) unless selected_by_checks.blank?
      trip_requests.update_all(state: params[:state], driver_id: params[:driver_id])
    end
  end

  # Custom validations
  def address_belongs_to_passenger
    return unless passenger

    errors.add(:address, :wrong_address) unless address.in?(passenger.addresses)
  end

  def validate_trip_to_past
    return unless scheduled_time

    if scheduled_time < Time.current && will_save_change_to_scheduled_time? && !current_user.has_role?(:admin)
      errors.add(:scheduled_time, :trip_to_past_now)
      raise ActiveRecord::Rollback
    end
    return unless !arrival_time.blank?

    if scheduled_time >= arrival_time && will_save_change_to_arrival_time?
      errors.add(:arrival_time, :trip_to_past) 
      raise ActiveRecord::Rollback
    end
  end

  def update_driver_notification
    TripRequestMailer.assign_driver(self).deliver_later
  end

  def update_state_notification
    TripRequestMailer.approved(self).deliver_later if state == 'approved'
  end

  def send_notification
    TripRequestMailer.created(self).deliver_now
  end

  def default_status
    status = :rejected if Time.current.hour > 19
  end

  def requesting_area
    user&.business_area&.code || user&.business_area&.name
  end

  def time_track_difference
    return unless arrival_time

    calculated_difference = Time.at(arrival_time - scheduled_time)
    calculated_difference = calculated_difference.day == 1 ? calculated_difference&.strftime('%H:%M') : (calculated_difference - 1.day)&.strftime('%d %H:%M')
  end

  def provider_created
    update_columns(provider_request: User.find(user_id)&.primary_role == 'provider')
  end

  def special?
    !special_trip.blank?
  end

  def transport_fee
    return unless address && address.commune

    fee = TransportFee.where(commune_id: address.commune_id).last
    return 0.0 unless fee

    special? && special_trip.companions > 0 ? fee.multi_fee : fee.single_fee
  end

  def after_working_hours?
    calendar = Business::Calendar.load(Date.current.year)

    rolled_forward = calendar.add_business_days(created_at, 1)
    created_at.hour >= 19 && rolled_forward.month >= scheduled_time.month && rolled_forward.day >= scheduled_time.day
  end

  def notify_to
    user.has_role?(:provider) ? user : trip_provider.user
  end

  def notify_message(action = 'create')
    I18n.t("notifiers.general_notifier.notification.trip_requests.#{action}", trip_id: id)
  end
end
