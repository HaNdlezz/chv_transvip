module Admin
  class CommunesController < AdminController
    load_and_authorize_resource
    before_action :set_form_url, only: %i[edit new create update]

    # GET /communes or /communes.json
    def index
      @q = @communes.ransack(params[:q])
      @communes = @q.result.includes(:region).page(params[:page]).per(params.dig(:paginator, :per_page) || 20)
      respond_to do |format|
        format.html
        format.csv { send_data Commune.to_csv(@q.result), filename: "Commune #{Time.current.strftime('%d-%m-%Y')}.csv" }
        format.xlsx do
          file = Passenger.to_xlsx(@q.result)
          File.open(file, 'r') do |f|
            send_data f.read, filename: "#{I18n.t('activerecord.attributes.commune.other')} #{Time.now.strftime('%d-%m-%Y')}.xlsx", type: 'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet'
          end
          File.delete(file) if file
        end
      end
    end

    # GET /communes/1 or /communes/1.json
    def show
    end

    # GET /communes/new
    def new
      @commune = Commune.new
    end

    # GET /communes/1/edit
    def edit
    end

    # POST /communes or /communes.json
    def create
      @commune = Commune.new(commune_params)

      respond_to do |format|
        if @commune.save
          format.html { redirect_to admin_commune_path(@commune), notice: "Commune was successfully created." }
          format.json { render :show, status: :created, location: @commune }
        else
          format.html { render new_admin_commune_path, alert: @commune.errors.full_messages.join(". ") }
          format.json { render json: @commune.errors, status: :unprocessable_entity }
        end
      end
    end

    # PATCH/PUT /communes/1 or /communes/1.json
    def update
      respond_to do |format|
        if @commune.update(commune_params)
          format.html { redirect_to admin_commune_path(@commune), notice: "Commune was successfully updated." }
          format.json { render :show, status: :ok, location: @commune }
        else
          format.html { render edit_admin_commune_path(@commune), alert: @commune.errors.full_messages.join(". ") }
          format.json { render json: @commune.errors, status: :unprocessable_entity }
        end
      end
    end

    # DELETE /communes/1 or /communes/1.json
    def destroy
      @commune.update_columns(available: false)

      respond_to do |format|
        format.html { redirect_to admin_communes_path, notice: "Commune was successfully destroyed." }
        format.json { head :no_content }
      end
    end

    def communes_for_address_form
      communes = {}
      Commune.short_list.map do |commune|
        communes[commune.id.to_s] = commune.name
      end
      render json: communes.to_json
    end

    private
      # Only allow a list of trusted parameters through.
      def commune_params
        params.require(:commune).permit(:name, :available, :region_id)
      end

      def set_form_url
        @form_url = params[:action].in?(%w[new create]) ? admin_communes_path : admin_commune_path(@commune)
      end
  end
end