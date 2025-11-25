module Admin
  class TripRequestsController < AdminController
    load_and_authorize_resource

    include ::TripRequestsSanitazer

    before_action :verify_permissions, except: %i[ index ]
    before_action :set_form_url, only: %i[ new new_special create edit update ]
    before_action :set_comments_form_url, only: %i[ show ]
    before_action :set_penalty_fees_form_url, only: %i[ show ]
    before_action :set_passengers, only: %i[ new new_special create edit update ]
    before_action :set_trip_providers, only: %i[ new new_special create edit update ]
    before_action :init_action_for_special_trips, only: %i[ create ]

    # GET /trip_requests or /trip_requests.json
    def index
      @mass_edit_trip_request = current_user.trip_requests.new
      @search_params = params[:q]
      @q = @trip_requests.ransack(params[:q])
      @trip_requests = @q.result.includes(:passenger, :cost_center, :trip_provider, address: :commune).order(scheduled_time: :desc).order("communes.name asc").page(params[:page]).per(params.dig(:paginator, :per_page) || 20)
      respond_to do |format|
        format.html
        format.csv { send_data Exporters::TripRequest.to_csv(@q.result), filename: "Solicitudes de viajes #{Time.current.strftime('%d-%m-%Y')}.csv" }
        format.xlsx do
          file = Exporters::TripRequest.to_xlsx(@q.result.includes(:passenger, :cost_center, :trip_provider, address: :commune).order(scheduled_time: :asc).order("communes.name asc"))
          File.open(file, 'r') do |f|
            send_data f.read, filename: "#{I18n.t('activerecord.attributes.trip_request.other')} #{Time.now.strftime('%d-%m-%Y')}.xlsx", type: 'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet'
          end
          File.delete(file) if file
        end
      end
    end

    # GET /trip_requests/1 or /trip_requests/1.json
    def show
      @my_comment = @trip_request.trip_request_comments.new(user_id: current_user.id)
      @my_penalty_fee = @trip_request.penalty_fees.new(user_id: current_user.id)
    end

    # GET /trip_requests/new
    def new
      @special_form = false

      @trip_request = TripRequest.new(user_id: current_user.id)
      @trip_request.trip_provider_id = TripProvider.first&.id
      @trip_request.build_address
    end

    # GET /trip_requests/new_special
    def new_special
      authorize! :new_special, TripRequest

      @special_form = true
      @trip_request = TripRequest.new(user_id: current_user.id)
      @trip_request.trip_provider_id = TripProvider.first&.id
      @trip_request.special = true
      @trip_request.build_address
      @trip_request.build_special_trip
      @trip_request.special_trip.build_address
    end

    # GET /trip_requests/1/edit
    def edit
      @special_form = !@trip_request.special_trip.blank?
    end

    # POST /trip_requests or /trip_requests.json
    def create
      build_params = trip_request_params.merge({ current_user: current_user })
      build_params[:aditional] ||= current_user.has_role?(:provider)
      build_params[:special] = @special_action
      @trip_request = TripRequest.new(build_params)
  
      respond_to do |format|
        if @trip_request.save
          format.html { redirect_to admin_trip_request_path(@trip_request), success: I18n.t('controllers.trip_requests.create.success') }
          format.json { render :show, status: :created, location: @trip_request }
        else
          flash[:alert] = I18n.t('controllers.trip_requests.create.error') + ": " + @trip_request.errors.full_messages.join(". ")
          format.html { redirect_to send(@special_action ? 'new_special_admin_trip_requests_path' : 'new_admin_trip_request_path') }
          format.json { render json: @trip_request.errors, status: :unprocessable_entity }
        end
      end
    end
  
    # PATCH/PUT /trip_requests/1 or /trip_requests/1.json
    def update
      respond_to do |format|
        @trip_request.assign_attributes(trip_request_params.merge({ current_user: current_user, state: match_penalty_state }))
        if @trip_request.save!
          format.html { redirect_to admin_trip_request_path(@trip_request), success: I18n.t('controllers.trip_requests.update.success') }
          format.json { render :show, status: :ok, location: @trip_request }
        else
          flash[:alert] = @trip_request.errors.full_messages.join(". ")
          format.html { render :edit }
          format.json { render json: @trip_request.errors, status: :unprocessable_entity }
        end
      end
    end
  
    # DELETE /trip_requests/1 or /trip_requests/1.json
    def destroy
      @trip_request.destroy
  
      respond_to do |format|
        format.html { redirect_to admin_trip_requests_path, notice: I18n.t('controllers.trip_requests.destroy.success') }
        format.json { head :no_content }
      end
    end
    
    def mass_update
      respond_to do |format|
        @q = @trip_requests.ransack(params[:q])
        @trip_requests = @q.result
        if TripRequest.mass_update(@trip_requests, params)
          format.html { redirect_to admin_trip_requests_path(q: query_params), success: I18n.t('controllers.trip_requests.update.success') }
        else
          format.html { redirect_to admin_trip_requests_path(q: query_params), success: I18n.t('controllers.trip_requests.update.error') }
        end
      end
    rescue StandardError => _e
      redirect_to admin_trip_requests_path(q: query_params), notice: I18n.t('controllers.trip_requests.update.error')
    end

    def acceptance
      @trip_request = TripRequest.find_by(id: params[:id] || params[:trip_request_id])
      respond_to do |format|
        if @trip_request.update(acceptance: true)
          format.html { redirect_to admin_trip_requests_path, success: I18n.t('controllers.trip_requests.update.success') }
          format.json { render :show, status: :ok, location: @trip_request }
        else
          flash[:alert] = @trip_request.errors.full_messages.join(". ")
          format.html { render :edit }
          format.json { render json: @trip_request.errors, status: :unprocessable_entity }
        end
      end
    end

    def erase
      @trip_request = TripRequest.find_by(id: params[:id] || params[:trip_request_id])
      respond_to do |format|
        if @trip_request.destroy
          format.html { redirect_to admin_trip_requests_path, success: I18n.t('controllers.trip_requests.destroy.success') }
          format.json { head :no_content }
        else
          flash[:alert] = @trip_request.errors.full_messages.join(". ")
          format.html { redirect_to admin_trip_requests_path }
          format.json { render json: @trip_request.errors, status: :unprocessable_entity }
        end
      end
    end

    private
      def query_params
        params.require(:q)
              .permit!
      end

      def match_penalty_state
        trip_request_params[:penalty_fee]&.to_i&.positive? ? :penalty : trip_request_params[:state]
      end

      def trip_request_params
        params.require(:trip_request)
              .permit(TripRequest.allowed_attributes)
      end

      def set_form_url
        @form_url = params[:action].in?(%w[new new_special create]) ? admin_trip_requests_path : admin_trip_request_path(@trip_request)
      end

      def set_comments_form_url
        @comments_form_url = admin_trip_request_comments_path
      end

      def set_penalty_fees_form_url
        @penalty_fees_form_url = admin_penalty_fees_path
      end

      def set_passengers
        @passengers = Passenger.accessible_by(current_ability).all.order(full_name: :asc)
      end
  
      def set_trip_providers
        @trip_providers = TripProvider.accessible_by(current_ability).all.order(name: :asc)
      end

      def verify_permissions
        redirect_to root_path if current_user.primary_role == 'visit'
      end

      def init_action_for_special_trips
        @special_action = request.referrer.include?('new_special')
      end
  end
end
