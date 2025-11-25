module Admin
  class TripProvidersController < AdminController
    load_and_authorize_resource
    before_action :set_form_url, only: %i[edit new create update]
  
    # GET /trip_providers or /trip_providers.json
    def index
      @q = @trip_providers.ransack(params[:q])
      @trip_providers = @q.result.page(params[:page]).per(params.dig(:paginator, :per_page) || 20)
      respond_to do |format|
        format.html
        format.csv { send_data TripProvider.to_csv(@q.result), filename: "TripProvider #{Time.current.strftime('%d-%m-%Y')}.csv" }
        format.xlsx do
          file = TripProvider.to_xlsx(@q.result)
          File.open(file, 'r') do |f|
            send_data f.read, filename: "#{I18n.t('activerecord.attributes.trip_provider.other')} #{Time.now.strftime('%d-%m-%Y')}.xlsx", type: 'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet'
          end
          File.delete(file) if file
        end        
      end
    end
  
    # GET /trip_providers/1 or /trip_providers/1.json
    def show
    end
  
    # GET /trip_providers/new
    def new
      @trip_provider = TripProvider.new
    end
  
    # GET /trip_providers/1/edit
    def edit
    end
  
    # POST /trip_providers or /trip_providers.json
    def create
      @trip_provider = TripProvider.new(trip_provider_params)
  
      respond_to do |format|
        if @trip_provider.save
          format.html { redirect_to admin_trip_provider_path(@trip_provider), notice: "Trip provider was successfully created." }
          format.json { render :show, status: :created, location: @trip_provider }
        else
          format.html { render new_admin_trip_provider_path, alert: @trip_provider.errors.full_messages.join(". ") }
          format.json { render json: @trip_provider.errors, status: :unprocessable_entity }
        end
      end
    end
  
    # PATCH/PUT /trip_providers/1 or /trip_providers/1.json
    def update
      respond_to do |format|
        if @trip_provider.update(trip_provider_params)
          format.html { redirect_to admin_trip_provider_path(@trip_provider), notice: "Trip provider was successfully updated." }
          format.json { render :show, status: :ok, location: @trip_provider }
        else
          format.html { render edit_admin_trip_provider_path(@trip_provider), alert: @trip_provider.errors.full_messages.join(". ") }
          format.json { render json: @trip_provider.errors, status: :unprocessable_entity }
        end
      end
    end
  
    # DELETE /trip_providers/1 or /trip_providers/1.json
    def destroy
      @trip_provider.update_columns(active: false)
  
      respond_to do |format|
        format.html { redirect_to admin_trip_providers_path, notice: "Trip provider was successfully destroyed." }
        format.json { head :no_content }
      end
    end
  
    private

      # Only allow a list of trusted parameters through.
      def trip_provider_params
        params.require(:trip_provider).permit(:name, :description, :contact_name, :contact_phone, :contact_email)
      end

      def set_form_url
        @form_url = params[:action].in?(%w[new create]) ? admin_trip_providers_path : admin_trip_provider_path(@trip_provider)
      end
  end
end
