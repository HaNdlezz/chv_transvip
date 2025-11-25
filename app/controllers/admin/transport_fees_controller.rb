class Admin::TransportFeesController < AdminController
  load_and_authorize_resource
  before_action :set_form_url, only: %i[edit new create update]

  # GET /transport_fees or /transport_fees.json
  def index
    @q = @transport_fees.ransack(params[:q])
    @transport_fees = @q.result.page(params[:page]).per(params.dig(:paginator, :per_page) || 20)
    respond_to do |format|
      format.html
      format.csv { send_data TransportFee.to_csv(@q.result), filename: "#{I18n.t('activerecord.attributes.transport_fee.other')} #{Time.current.strftime('%d-%m-%Y')}.csv" }
      format.xlsx do
        file = TransportFee.to_xlsx(@q.result)
        File.open(file, 'r') do |f|
          send_data f.read, filename: "#{I18n.t('activerecord.attributes.transport_fee.other')} #{Time.now.strftime('%d-%m-%Y')}.xlsx", type: 'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet'
        end
        File.delete(file) if file
      end
    end
  end

  # GET /transport_fees/1 or /transport_fees/1.json
  def show
  end

  # GET /transport_fees/new
  def new
    @transport_fee = TransportFee.new
  end

  # GET /transport_fees/1/edit
  def edit
  end

  # POST /transport_fees or /transport_fees.json
  def create
    @transport_fee = TransportFee.new(transport_fee_params)

    respond_to do |format|
      if @transport_fee.save
        format.html { redirect_to admin_transport_fee_url(@transport_fee), notice: "Transport fee was successfully created." }
        format.json { render :show, status: :created, location: @transport_fee }
      else
        format.html { redirect_to new_admin_transport_fee_url, alert: @transport_fee.errors.full_messages.join(". ") }
        format.json { render json: @transport_fee.errors, status: :unprocessable_entity }
      end
    end
  end

  # PATCH/PUT /transport_fees/1 or /transport_fees/1.json
  def update
    respond_to do |format|
      if @transport_fee.update(transport_fee_params)
        format.html { redirect_to admin_transport_fee_url(@transport_fee), notice: "Transport fee was successfully updated." }
        format.json { render :show, status: :ok, location: @transport_fee }
      else
        format.html { redirect_to edit_admin_transport_fee_url(@transport_fee), alert: @transport_fee.errors.full_messages.join(". ") }
        format.json { render json: @transport_fee.errors, status: :unprocessable_entity }
      end
    end
  end

  # DELETE /transport_fees/1 or /transport_fees/1.json
  def destroy
    @transport_fee.destroy

    respond_to do |format|
      format.html { redirect_to transport_fees_url, notice: "Transport fee was successfully destroyed." }
      format.json { head :no_content }
    end
  end

  private
    # Use callbacks to share common setup or constraints between actions.
    def set_transport_fee
      @transport_fee = TransportFee.find(params[:id])
    end

    # Only allow a list of trusted parameters through.
    def transport_fee_params
      params.require(:transport_fee).permit(TransportFee.allowed_attributes)
    end

    def set_form_url
      @form_url = params[:action].in?(%w[new create]) ? admin_transport_fees_path : admin_transport_fee_path(@transport_fee)
    end
end
