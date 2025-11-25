module MassUploadable
  extend ActiveSupport::Concern

  included do
    class << self
      def build_from_hash(hash)
        @hash = hash
        @trip_request = TripRequest.new
        validate_passenger_info
        validate_address_info
        validate_cost_center_info
        validate_trip_provider_info
        validate_user_info

        @trip_request.scheduled_time = build_scheduled_time(@hash[:scheduled_date], @hash[:scheduled_time])
        @trip_request.trip_type = (@hash[:trip_type]&.downcase === 'recogida' ? 'pickup' : 'delivery') if @hash[:trip_type]
        @trip_request.contact_phone = @hash[:contact_phone]
        @trip_request.contact_email = @hash[:contact_email]
        @trip_request.mass_upload_id = @hash[:mass_upload_id]
        @trip_request.aditional = @hash[:aditional] ? @hash[:aditional] == "Si" : false
        @trip_request.trip_request_comments.new(
          user_id: @hash[:user_id],
          text: @hash[:comment]
        ) unless @hash[:comment].blank?
        validate_info
        # @trip_request.validate
        @trip_request
      end

      def validate_user_info
        @trip_request.user_id = User.find_by(full_name: @hash[:user_name])&.id || @hash[:user_id]
      end

      def validate_passenger_info
        passenger = Passenger.where("dni like ?", "%#{@hash[:passenger_dni].to_s.strip}%").first
        @trip_request.errors.add(:passenger, "No existe el pasajero con dni #{@hash[:passenger_dni]}") unless passenger
        @trip_request.passenger = passenger
        passenger
      end

      def validate_address_info
        # address = passenger&.has_address?(@hash[:address_code].to_s.strip)
        address = Address.create(
            street: @hash[:address_street].to_s.strip,
            number: @hash[:address_number].to_s.strip,
            complement: @hash[:address_complement].to_s.strip,
            commune_id: Commune.where('LOWER(name) = ?', @hash[:address_commune].to_s.strip&.downcase).first&.id || Commune.first&.id
        )
        address ? (@trip_request.address = address) : @trip_request.errors.add(:address, "La dirección no existe o no pertenece al pasajero")
      end

      def validate_cost_center_info
        cost_center = CostCenter.find_by(name: @hash[:cost_center].to_s.strip)
        cost_center ? (@trip_request.cost_center = cost_center) : @trip_request.errors.add(:cost_center, 'El centro de costo no existe')
      end

      def validate_trip_provider_info
        trip_provider = TripProvider.where('lower(name) = ?', @hash[:trip_provider].to_s&.downcase&.strip).first
        trip_provider ? (@trip_request.trip_provider = trip_provider) : @trip_request.errors.add(:trip_provider, 'El proveedor no existe')
      end

      def validate_info
        @trip_request.errors.add(:arrival_time, 'Se debe especificar fecha y hora') if @trip_request.scheduled_time.blank?
        @trip_request.errors.add(:trip_type, '*Se está obviando el tipo de viaje como reparto') if @hash[:trip_type].blank?
        @trip_request.valid_attributes?(:contact_phone)
      end

      def build_scheduled_time(scheduled_date, scheduled_time)
        return if scheduled_date.blank? || scheduled_time.blank?

        offset = Time.now.in_time_zone(Time.zone.name).utc_offset / 3600
        time = Time.at(scheduled_time).to_formatted_s(:time)
        date_string = "#{scheduled_date} #{time} #{offset}"
        DateTime.strptime(date_string, '%Y-%m-%d %H:%M %z')
      end
    end
  end
end
