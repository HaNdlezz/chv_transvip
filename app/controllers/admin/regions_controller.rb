module Admin
  class RegionsController < AdminController
    load_and_authorize_resource
    before_action :set_form_url, only: %i[edit new create update]

    # GET /regions or /regions.json
    def index
      @q = @regions.ransack(params[:q])
      @regions = @q.result.page(params[:page]).per(params.dig(:paginator, :per_page) || 20)
      respond_to do |format|
        format.html
        format.csv { send_data Region.to_csv(@q.result), filename: "Region #{Time.current.strftime('%d-%m-%Y')}.csv" }
        format.xlsx do
          file = Region.to_xlsx(@q.result)
          File.open(file, 'r') do |f|
            send_data f.read, filename: "#{I18n.t('activerecord.attributes.region.other')} #{Time.now.strftime('%d-%m-%Y')}.xlsx", type: 'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet'
          end
          File.delete(file) if file
        end
      end
    end

    # GET /regions/1 or /regions/1.json
    def show
    end

    # GET /regions/new
    def new
      @region = Region.new
    end

    # GET /regions/1/edit
    def edit
    end

    # POST /regions or /regions.json
    def create
      @region = Region.new(region_params)

      respond_to do |format|
        if @region.save
          format.html { redirect_to admin_region_path(@region), notice: "Region was successfully created." }
          format.json { render :show, status: :created, location: @region }
        else
          format.html { render new_admin_region_path, alert: @region.errors.full_messages.join(". ") }
          format.json { render json: @region.errors, status: :unprocessable_entity }
        end
      end
    end

    # PATCH/PUT /regions/1 or /regions/1.json
    def update
      respond_to do |format|
        if @region.update(region_params)
          format.html { redirect_to admin_region_path(@region), notice: "Region was successfully updated." }
          format.json { render :show, status: :ok, location: @region }
        else
          format.html { render edit_admin_region_path(@region), alert: @region.errors.full_messages.join(". ") }
          format.json { render json: @region.errors, status: :unprocessable_entity }
        end
      end
    end

    # DELETE /regions/1 or /regions/1.json
    def destroy
      @region.destroy

      respond_to do |format|
        format.html { redirect_to admin_regions_path, notice: "Region was successfully destroyed." }
        format.json { head :no_content }
      end
    end

    private
      # Only allow a list of trusted parameters through.
      def region_params
        params.require(:region).permit(:name, :available)
      end

      def set_form_url
        @form_url = params[:action].in?(%w[new create]) ? admin_regions_path : admin_region_path(@region)
      end
  end
end