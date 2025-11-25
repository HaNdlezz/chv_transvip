module Admin
  class MassUpdatesController < AdminController
    before_action :set_mass_update, only: %i[ new mass_update ]
    skip_before_action :verify_authenticity_token, only: [:mass_update]
  
    def new
    end

    def mass_update
      updated_trip_request = []
      @trip_requests.each do |data|
        trip_request = data[:trip_request]
        updated_trip_request << trip_request if trip_request.save
        trip_request.trip_request_comments.each(&:save)
      end
      respond_to do |format|
        if updated_trip_request.size > 0
          format.html { redirect_to admin_trip_requests_path(q: { id_in: updated_trip_request.pluck(:id) }), success: "Se actualizaron #{updated_trip_request.size} solicitudes de viaje" }
        else
          format.html { redirect_to admin_trip_requests_path, notice: "No se actualizaron solicitudes de viaje" }
        end
      end
    end

    private
      def set_mass_update
        file = params[:mass_update_file]
        @trip_requests =
          if file
            temp_trs = Importers::TripRequest.new(file_path: params[:mass_update_file]).validate_trip_requests
            raise if temp_trs.blank?

            temp_trs
          else
            []
          end
      rescue StandardError => _e
        redirect_to new_admin_mass_update_path, notice: 'Ocurrió un error intentando leer el archivo adjunto. Intente con otro archivo.'
      end

      def mass_update_params
        params.require(:mass_update).permit(:user_id, :file)
      end
  end
end
