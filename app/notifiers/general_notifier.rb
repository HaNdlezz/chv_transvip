# To deliver this notification:
#
# GeneralNotifier.with(record: @post, message: "New post").deliver(User.all)

class GeneralNotifier < ApplicationNotifier
  # Add your delivery methods
  #
  # deliver_by :email do |config|
  #   config.mailer = "UserMailer"
  #   config.method = "new_post"
  # end
  #
  # bulk_deliver_by :slack do |config|
  #   config.url = -> { Rails.application.credentials.slack_webhook_url }
  # end
  #
  # deliver_by :custom do |config|
  #   config.class = "MyDeliveryMethod"
  # end

  # deliver_by :database, format: :to_database
  
  # def to_database
  #   {
  #     type: params[:class_name],
  #     params: params
  #   }
  # end

  # Add required params
  #
  required_param :message

  notification_methods do
    # URL helpers are accessible in notifications
    # Don't forget to set your default_url_options so Rails knows how to generate urls
    def url
      case record.class.name
      when 'TripRequestComment'
        admin_trip_request_path(record.trip_request)
      when 'PenaltyFee'
        admin_trip_request_path(record.trip_request)
      when 'TripRequest'
        admin_trip_request_path(record)
      else
        '#'
      end
    end

    def message
      params[:message]
    end

    def type
      params[:class_name]
    end
  end
end
