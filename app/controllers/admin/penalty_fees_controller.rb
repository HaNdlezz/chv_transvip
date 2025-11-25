module Admin
  class PenaltyFeesController < AdminController
    before_action :set_penalty_fee, only: %i[show new edit update destroy]
    before_action :set_form_url, only: %i[edit new create update]

    def show; end

    def new
      @penalty_fee = PenaltyFee.new
    end

    def edit; end

    def create
      @penalty_fee = PenaltyFee.new(penalty_fee_params)
      respond_to do |format|
        if @penalty_fee.save
          format.html { redirect_to admin_trip_request_path(@penalty_fee.trip_request_id), notice: I18n.t('controllers.penalty_fees.create.success') }
          format.json { render :show, status: :created, location: @penalty_fee }
        else
          format.html { redirect_to admin_trip_request_path(@penalty_fee.trip_request_id), notice: I18n.t('controllers.penalty_fees.create.error') + ": " + @penalty_fee.errors.full_messages.join(". ") }
          format.json { render json: @penalty_fee.errors, status: :unprocessable_entity }
        end
      end
    end

    def update
      respond_to do |format|
        if @penalty_fee.update(penalty_fee_params)
          format.html { redirect_to admin_trip_request_path(@penalty_fee.trip_request_id), notice: I18n.t('controllers.penalty_fees.update.success') }
          format.json { render :show, status: :created, location: @penalty_fee }
        else
          format.html { redirect_to admin_trip_request_path(@penalty_fee.trip_request_id), notice: I18n.t('controllers.penalty_fees.update.error') }
          format.json { render json: @penalty_fee.errors, status: :unprocessable_entity }
        end
      end
    end

    def destroy
      trip_request_id = @penalty_fee.trip_request_id
      respond_to do |format|
        if @penalty_fee.destroy
          format.html { redirect_to admin_trip_request_path(trip_request_id), notice: I18n.t('controllers.penalty_fees.destroy.success') }
          format.json { render :show, status: :ok, location: @penalty_fee }
        else
          format.html { redirect_to admin_trip_request_path(trip_request_id), notice: I18n.t('controllers.penalty_fees.destroy.error') }
          format.json { render json: @penalty_fee.errors, status: :unprocessable_entity }
        end
      end
    end

    private

    def penalty_fee_params
      params.require(:penalty_fee).permit(PenaltyFee.allowed_attributes)
    end

    def set_penalty_fee
      @penalty_fee = PenaltyFee.find_by(id: params[:id] || params[:penalty_fee_id])
    end

    def set_form_url
      @form_url = params[:action].in?(%w[new create]) ? admin_penalty_fees_path : admin_penalty_fee_path(@penalty_fee)
    end
  end
end