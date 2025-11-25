module Admin
  class BusinessAreasController < AdminController
    load_and_authorize_resource
    before_action :set_form_url, only: %i[edit new create update]

    # GET /business_areas or /business_areas.json
    def index
      @q = @business_areas.ransack(params[:q])
      @business_areas = @q.result.page(params[:page]).per(params.dig(:paginator, :per_page) || 20)
      respond_to do |format|
        format.html
        format.csv { send_data BusinessArea.to_csv(@q.result), filename: "BusinessArea #{Time.current.strftime('%d-%m-%Y')}.csv" }
        format.xlsx do
          file = Passenger.to_xlsx(@q.result)
          File.open(file, 'r') do |f|
            send_data f.read, filename: "#{I18n.t('activerecord.attributes.business_area.other')} #{Time.now.strftime('%d-%m-%Y')}.xlsx", type: 'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet'
          end
          File.delete(file) if file
        end
      end
    end

    # GET /business_areas/1 or /business_areas/1.json
    def show
    end

    # GET /business_areas/new
    def new
      @business_area = BusinessArea.new
    end

    # GET /business_areas/1/edit
    def edit
    end

    # POST /business_areas or /business_areas.json
    def create
      @business_area = BusinessArea.new(business_area_params)

      respond_to do |format|
        if @business_area.save
          format.html { redirect_to admin_business_area_path(@business_area), notice: "BusinessArea was successfully created." }
          format.json { render :show, status: :created, location: @business_area }
        else
          format.html { render new_admin_business_area_path, alert: @business_area.errors.full_messages.join(". ") }
          format.json { render json: @business_area.errors, status: :unprocessable_entity }
        end
      end
    end

    # PATCH/PUT /business_areas/1 or /business_areas/1.json
    def update
      respond_to do |format|
        if @business_area.update(business_area_params)
          format.html { redirect_to admin_business_area_path(@business_area), notice: "BusinessArea was successfully updated." }
          format.json { render :show, status: :ok, location: @business_area }
        else
          format.html { render edit_admin_business_area_path(@business_area), alert: @business_area.errors.full_messages.join(". ") }
          format.json { render json: @business_area.errors, status: :unprocessable_entity }
        end
      end
    end

    # DELETE /business_areas/1 or /business_areas/1.json
    def destroy
      @business_area.destroy

      respond_to do |format|
        format.html { redirect_to admin_business_areas_path, notice: "BusinessArea was successfully destroyed." }
        format.json { head :no_content }
      end
    end

    def business_areas_for_address_form
      business_areas = {}
      BusinessArea.all.map do |business_area|
        business_areas[business_area.id.to_s] = business_area.name
      end
      render json: business_areas.to_json
    end

    private
      # Only allow a list of trusted parameters through.
      def business_area_params
        params.require(:business_area).permit(BusinessArea.allowed_attributes)
      end

      def set_form_url
        @form_url = params[:action].in?(%w[new create]) ? admin_business_areas_path : admin_business_area_path(@business_area)
      end
  end
end