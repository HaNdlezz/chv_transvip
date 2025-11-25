module ExceptionHandler
  extend ActiveSupport::Concern
  REMOTE_ENVIRONMENTS = %w[staging production].freeze
  NOT_FOUND_EXCEPTIONS = [ActiveRecord::RecordNotFound,
                          ActiveRecord::RecordInvalid,
                          ActionController::RoutingError].freeze

  if Rails.env.in?(REMOTE_ENVIRONMENTS)
    included do
      rescue_from *NOT_FOUND_EXCEPTIONS do
        not_found
      end
      rescue_from NoMethodError do |exception|
        Rails.logger.info { "============= ERROR ===============" }
        Rails.logger.info { "MESSAGE: #{exception.message}" }
        Rails.logger.info { exception.backtrace.first(5).join("\n") }
        Rails.logger.info { "============= END OF ERROR ===============" }
        internal_server_error
      end
    end
  end

  def not_found
    render file: "#{Rails.root}/public/404.html", layout: true, status: :not_found
  end

  private
  def internal_server_error
    render file: "#{Rails.root}/public/500.html",
           layout: false, status: :internal_server_error
  end
end
