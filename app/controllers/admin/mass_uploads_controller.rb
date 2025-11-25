module Admin
  class MassUploadsController < AdminController
    before_action :set_mass_upload, only: %i[ show ]
  
    def new
      @mass_upload = MassUpload.new
    end

    def create
      @mass_upload = MassUpload.new(mass_upload_params)
      respond_to do |format|
        if @mass_upload.file.present? && @mass_upload.save
          if @mass_upload.validate_trip_requests.size.positive?
            format.html { redirect_to admin_mass_upload_path(@mass_upload), success: "La carga masiva fue creada exitosamente" }
          else
            @mass_upload.destroy
            format.html { redirect_to new_admin_mass_upload_path, alert: "No se identificaron solicitudes de viaje" }
          end
        else
          format.html { render new_admin_mass_upload_path, status: :unprocessable_entity }
          format.json { render json: @mass_upload.errors, status: :unprocessable_entity }
        end
      end
    rescue StandardError => _e
      puts "#{_e.message} \n #{_e.backtrace.first(5).join("\n")}"
      redirect_to new_admin_mass_upload_path, notice: 'Ocurrió un error intentando leer el archivo adjunto. Intente con otro archivo.'
    end

    def show
      @new_mass_upload = MassUpload.new
    end

    def mass_create
      @mass_upload = MassUpload.find(params[:id])
      @trip_requests = @mass_upload.validate_trip_requests
      created_trip_request = []
      @trip_requests.each do |data|
        trip_request = data[:trip_request]
        created_trip_request << trip_request if trip_request.save
      end
      respond_to do |format|
        if created_trip_request.size > 0
          format.html { redirect_to admin_trip_requests_path(q: { mass_upload_id_eq: params[:id] }), success: "Se crearon #{created_trip_request.size} solicitudes de viaje" }
        else
          format.html { redirect_to admin_trip_requests_path, notice: "No se crearon solicitudes de viaje" }
        end
      end
    end

    def download_template
      file = Exporters::MassUploadTemplate.export_template(current_ability)
      # Workaround to delete file after download
      File.open(file, 'r') do |f|
        send_data f.read, filename: "plantilla #{Time.now.strftime('%d-%m-%Y')}.xlsm", type: 'application/vnd.ms-excel.sheet.macroenabled.12'
      end
      File.delete(file) if file
    end

    private
      def set_mass_upload
        @mass_upload = MassUpload.accessible_by(current_ability).find_by(id: params[:id])
        @validated_trip_requests = @mass_upload.validate_trip_requests
      end

      def mass_upload_params
        params.require(:mass_upload).permit(:user_id, :file)
      end
  end
end
