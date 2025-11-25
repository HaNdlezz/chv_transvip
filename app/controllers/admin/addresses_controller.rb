module Admin
  class AddressesController < AdminController
    load_and_authorize_resource

    before_action :set_form_url, only: %i[edit new create update]

    # GET /addresses or /addresses.json
    def index
      @addresses = Address.all.page(params[:page]).per(params.dig(:paginator, :per_page) || 20)
      respond_to do |format|
        format.html
        format.csv { send_data Address.to_csv(@addresses), filename: "Address #{Time.current.strftime('%d-%m-%Y')}.csv" }
        format.xlsx do
          file = Address.to_xlsx(@addresses)
          File.open(file, 'r') do |f|
            send_data f.read, filename: "#{I18n.t('activerecord.attributes.address.other')} #{Time.now.strftime('%d-%m-%Y')}.xlsx", type: 'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet'
          end
          File.delete(file) if file
        end
      end
    end

    # GET /addresses/1 or /addresses/1.json
    def show
    end

    # GET /addresses/new
    def new
      @address = Address.new(passenger_id: params[:passenger_id])
    end

    # GET /addresses/1/edit
    def edit
    end

    # POST /addresses or /addresses.json
    def create
      @address = Address.new(address_params)

      respond_to do |format|
        if @address.save
          format.html { redirect_to admin_address_path(@address), notice: "Address was successfully created." }
          format.json { render :show, status: :created, location: @address }
        else
          format.html { redirect_to new_admin_address_path, alert: @address.errors.full_messages.join(". ") }
          format.json { render json: @address.errors, status: :unprocessable_entity }
        end
      end
    end

    # PATCH/PUT /addresses/1 or /addresses/1.json
    def update
      respond_to do |format|
        if @address.update(address_params)
          format.html { redirect_to admin_address_path(@address), notice: "Address was successfully updated." }
          format.json { render :show, status: :ok, location: @address }
        else
          format.html { redirect_to edit_admin_address_path(@address), alert: @address.errors.full_messages.join(". ") }
          format.json { render json: @address.errors, status: :unprocessable_entity }
        end
      end
    end

    # DELETE /addresses/1 or /addresses/1.json
    def destroy
      @address.destroy

      respond_to do |format|
        format.html { redirect_to admin_addresses_path, notice: "Address was successfully destroyed." }
        format.json { head :no_content }
      end
    end

    private
      # Only allow a list of trusted parameters through.
      def address_params
        params.require(:address).permit(:street, :number, :complement, :kind, :commune_id, :passenger_id)
      end

      def set_form_url
        @form_url = params[:action].in?(%w[new create]) ? admin_addresses_path : admin_address_path(@address)
      end
  end
end