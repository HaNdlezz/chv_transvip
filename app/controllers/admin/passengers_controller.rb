module Admin
  class PassengersController < AdminController
    load_and_authorize_resource
    before_action :set_form_url, only: %i[edit new create update]

    # GET /passengers or /passengers.json
    def index
      @q = @passengers.ransack(params[:q])
      @passengers = @q.result.page(params[:page]).per(params.dig(:paginator, :per_page) || 20)
      respond_to do |format|
        format.html
        format.csv { send_data Passenger.to_csv(@q.result), filename: "Passengers #{Time.current.strftime('%d-%m-%Y')}.csv" }
        format.xlsx do
          file = Passenger.to_xlsx(@q.result)
          File.open(file, 'r') do |f|
            send_data f.read, filename: "#{I18n.t('activerecord.attributes.passenger.other')} #{Time.now.strftime('%d-%m-%Y')}.xlsx", type: 'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet'
          end
          File.delete(file) if file
        end
      end
    end

    # GET /passengers/1 or /passengers/1.json
    def show
    end

    # GET /passengers/new
    def new
      @passenger = Passenger.new(
        user_id: current_user.id,
        boss_identifier: current_user.boss_identifier
      )
    end

    # GET /passengers/1/edit
    def edit
    end

    # POST /passengers or /passengers.json
    def create
      pre_passenger_params = passenger_params
      pre_passenger_params.merge!(
        user_id: current_user.id,
        boss_identifier: current_user.boss_identifier
      ) unless current_user.has_role?(:admin)
      @passenger = Passenger.new(pre_passenger_params)

      respond_to do |format|
        if @passenger.save
          format.html { redirect_to admin_passenger_path(@passenger), notice: "Passenger was successfully created." }
          format.json { render :show, status: :created, location: @passenger }
        else
          format.html { redirect_to new_admin_passenger_path, alert: @passenger.errors.full_messages.join(". ") }
          format.json { render json: @passenger.errors, status: :unprocessable_entity }
        end
      end
    end

    # PATCH/PUT /passengers/1 or /passengers/1.json
    def update
      respond_to do |format|
        if @passenger.update(passenger_params)
          format.html { redirect_to admin_passenger_path(@passenger), notice: "Passenger was successfully updated." }
          format.json { render :show, status: :ok, location: @passenger }
        else
          format.html { render edit_admin_passenger_path(@passenger), alert: @passenger.errors.full_messages.join(". ") }
          format.json { render json: @passenger.errors, status: :unprocessable_entity }
        end
      end
    end

    # DELETE /passengers/1 or /passengers/1.json
    def destroy
      respond_to do |format|
        if @passenger.update_columns(active: false)
          format.html { redirect_to admin_passengers_path, notice: "Passenger was successfully destroyed." }
          format.json { head :no_content }
        else
          format.html { redirect_to admin_passengers_path, alert: @passenger.errors.full_messages.join(". ") }
          format.json { render json: @passenger.errors, status: :unprocessable_entity }
        end
      end
    end

    def passengers_for_address_form
      passengers = {}
      iterable_passengers = Passenger.accessible_by(current_ability).where(active: true).order(full_name: :asc)
      iterable_passengers = iterable_passengers.first(50) if current_user.primary_role == 'provider'
      iterable_passengers.map do |passenger|
        passengers[passenger.id.to_s] = passenger.capitalized_name
      end
      render json: passengers.to_json
    end

    def contact_data
      @passenger = Passenger.find_by(id: params[:id] || params[:passenger_id])
      render json: { phone: @passenger.phone, email: @passenger.email }.to_json
    end

    def sync_data
      job = Passenger.delay.sync
      render json: { job_id: job.id }
    end

    def check_job_status
      job = Delayed::Job.unscoped.find_by(id: params[:job_id])
      job_status =
        if job && job.attempts < 3
          'running'
        elsif job && job.attempts >= 3
          'failed'
        else
          'success'
        end
      render json: { job_status:  job_status }
    end

    private
      # Only allow a list of trusted parameters through.
      def passenger_params
        params.require(:passenger).permit(Passenger.allowed_attributes)
      end

      def set_form_url
        @form_url = params[:action].in?(%w[new create]) ? admin_passengers_path : admin_passenger_path(@passenger)
      end
  end
end