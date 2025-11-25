module Admin
  class DriversController < AdminController
    load_and_authorize_resource
    before_action :set_form_url, only: %i[edit new create update]
  
    # GET /drivers or /drivers.json
    def index
      @q = @drivers.ransack(params[:q])
      @drivers = @q.result.page(params[:page]).per(params.dig(:paginator, :per_page) || 20)
      respond_to do |format|
        format.html
        format.csv { send_data Driver.to_csv(@q.result), filename: "Driver #{Time.current.strftime('%d-%m-%Y')}.csv" }
        format.xlsx do
          file = Driver.to_xlsx(@q.result)
          File.open(file, 'r') do |f|
            send_data f.read, filename: "#{I18n.t('activerecord.attributes.driver.other')} #{Time.now.strftime('%d-%m-%Y')}.xlsx", type: 'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet'
          end
          File.delete(file) if file
        end
      end
    end
  
    # GET /drivers/1 or /drivers/1.json
    def show
    end

    # GET /drivers/new
    def new
      @driver = Driver.new
    end
  
    # GET /drivers/1/edit
    def edit
    end
  
    # POST /drivers or /drivers.json
    def create
      @driver = Driver.new(driver_params)
  
      respond_to do |format|
        if @driver.save
          format.html { redirect_to admin_driver_path(@driver), notice: "Driver was successfully created." }
          format.json { render :show, status: :created, location: @driver }
        else
          format.html { redirect_to new_admin_driver_path, alert: @driver.errors.full_messages.join(". ") }
          format.json { render json: @driver.errors, status: :unprocessable_entity }
        end
      end
    end
  
    # PATCH/PUT /drivers/1 or /drivers/1.json
    def update
      respond_to do |format|
        if @driver.update(driver_params)
          format.html { redirect_to admin_driver_path(@driver), notice: "Driver was successfully updated." }
          format.json { render :show, status: :ok, location: @driver }
        else
          format.html { redirect_to edit_admin_driver_path(@driver), alert: @driver.errors.full_messages.join(". ") }
          format.json { render json: @driver.errors, status: :unprocessable_entity }
        end
      end
    end
  
    # DELETE /drivers/1 or /drivers/1.json
    def destroy
      @driver.update_columns(active: false)
  
      respond_to do |format|
        format.html { redirect_to admin_drivers_path, notice: "Driver was successfully destroyed." }
        format.json { head :no_content }
      end
    end

    def drivers_for_form
      trip_provider = TripProvider.find_by(id: params[:trip_provider_id])
      drivers = {}
      iterable_drivers = trip_provider.drivers.accessible_by(current_ability)
      iterable_drivers.map do |driver|
        drivers[driver.id.to_s] = driver.full_name
      end
      render json: drivers.to_json
    end
  
    private

      # Only allow a list of trusted parameters through.
      def driver_params
        params.require(:driver).permit(Driver.allowed_attributes)
      end

      def set_form_url
        @form_url = params[:action].in?(%w[new create]) ? admin_drivers_path : admin_driver_path(@driver)
      end
  end
end
