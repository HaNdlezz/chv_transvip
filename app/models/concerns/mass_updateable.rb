module MassUpdateable
  extend ActiveSupport::Concern

  included do
    class << self
      def update_from_hash(hash)
        @hash = hash
        @trip_request = TripRequest.find_by(id: @hash[:id])
        return unless @trip_request

        if validate_all_together
          @trip_request.errors.add(:id, "No información para actualizar en esta solicitud de viaje")
        else
          validate_driver
          @trip_request.arrival_time = build_arrival_time(@hash[:arrival_time_date], @hash[:arrival_time_time])
          @trip_request.aditional = @hash[:aditional] ? @hash[:aditional] == "Si" : false
          @trip_request.state = TripRequest.states.find { |k, v| I18n.t("activerecord.attributes.trip_request.states.#{k.to_s}").downcase == @hash[:state]&.downcase }&.first || @trip_request.state
        end
        @trip_request
      end

      def validate_driver
        driver = Driver.where("dni like ?", "%#{@hash[:driver]&.to_s&.strip}%")
                       .or(Driver.where("LOWER(full_name) like ?", "%#{@hash[:driver]&.to_s&.strip&.downcase}%"))
                       .or(Driver.where("LOWER(email) like ?", "%#{@hash[:driver]&.to_s&.strip&.downcase}%"))
                       .or(Driver.where("phone like ?", "%#{@hash[:driver]&.to_s&.strip&.downcase}%"))
                       .or(Driver.where("LOWER(vehicle_identification) like ?", "%#{@hash[:driver].to_s.strip}%")).first
        @trip_request.errors.add(:driver, "No existe el conductor que contenga #{@hash[:driver]} como información") unless driver
        @trip_request.driver = driver
        driver
      end

      def validate_all_together
        @hash[:arrival_time_date].blank? && @hash[:arrival_time_time].blank? && @hash[:driver].blank? && @hash[:state].blank?
      end

      def build_arrival_time(arrival_time_date, arrival_time_time)
        return if arrival_time_date.blank? || arrival_time_time.blank?

        offset = Time.now.in_time_zone(Time.zone.name).utc_offset / 3600
        time = arrival_time_time.to_time.to_formatted_s(:time)
        date_string = "#{arrival_time_date} #{time} #{offset}"
        date_string.to_datetime.strftime('%Y-%m-%d %H:%M %z')
      rescue StandardError => _e
        build_arrival_time_after_integers(arrival_time_date, arrival_time_time)
      end

      def build_arrival_time_after_integers(arrival_time_date, arrival_time_time)
        offset = Time.now.in_time_zone(Time.zone.name).utc_offset / 3600
        time = Time.at(arrival_time_time).to_formatted_s(:time)
        date_string = "#{arrival_time_date} #{time} #{offset}"
        date_string.to_datetime.strftime('%Y-%m-%d %H:%M %z')
      end
    end
  end
end
