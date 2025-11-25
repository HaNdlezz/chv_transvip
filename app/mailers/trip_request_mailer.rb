class TripRequestMailer < ApplicationMailer
  default from: 'system_notification@chvtransport.com'

  def assign_driver(trip_request)
    @passenger = trip_request.passenger
    @driver = trip_request.driver
    mail(to: @passenger.email, subject: I18n.t('mailers.trip_requests.assign_driver.subject'))
  end

  def created(trip_request)
    return if trip_request.user.blank?

    @trip_request = trip_request
    @user = trip_request.user
    mail(to: 'michel@datart.cl', subject: I18n.t('mailers.trip_requests.created.subject', id: trip_request.id))
  end

  def approved(trip_request)
    return if trip_request.user.blank?

    @trip_request = trip_request
    @user = trip_request.user
    @trip_provider = trip_request.trip_provider
    mail(to: @user.email, subject: I18n.t('mailers.trip_requests.approved.subject', id: trip_request.id))
  end
  
  def time_threshold_batch(trip_provider, file_path, date)
    return if file_path.blank? || trip_provider.contact_email.blank?

    @trip_provider = trip_provider
    attachments["#{I18n.t('activerecord.attributes.trip_request.other')} #{Time.now.strftime('%d-%m-%Y')}.xlsx"] = File.read(file_path)
    mail(to: trip_provider.contact_email, bcc: ['michel@datart.cl'], subject: I18n.t('mailers.trip_requests.threshold_batch.subject', date: date))
  end
end
