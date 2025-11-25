module Admin
  class CostCentersController < AdminController
    load_and_authorize_resource
    before_action :set_form_url, only: %i[edit new create update]

    # GET /cost_centers or /cost_centers.json
    def index
      @q = @cost_centers.ransack(params[:q])
      @cost_centers = @q.result.includes(:user).page(params[:page]).per(params.dig(:paginator, :per_page) || 20)
      respond_to do |format|
        format.html
        format.csv { send_data CostCenter.to_csv(@q.result), filename: "CostCenter #{Time.current.strftime('%d-%m-%Y')}.csv" }
        format.xlsx do
          file = CostCenter.to_xlsx(@q.result)
          File.open(file, 'r') do |f|
            send_data f.read, filename: "#{I18n.t('activerecord.attributes.cost_center.other')} #{Time.now.strftime('%d-%m-%Y')}.xlsx", type: 'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet'
          end
          File.delete(file) if file
        end
      end
    end

    # GET /cost_centers/1 or /cost_centers/1.json
    def show
    end

    # GET /cost_centers/new
    def new
      @cost_center = CostCenter.new
    end

    # GET /cost_centers/1/edit
    def edit
    end

    # POST /cost_centers or /cost_centers.json
    def create
      @cost_center = CostCenter.new(cost_center_params)

      respond_to do |format|
        if @cost_center.save
          format.html { redirect_to admin_cost_center_path(@cost_center), notice: "Cost center was successfully created." }
          format.json { render :show, status: :created, location: @cost_center }
        else
          format.html { render new_cost_center_path, alert: @cost_center.errors.full_messages.join(". ") }
          format.json { render json: @cost_center.errors, status: :unprocessable_entity }
        end
      end
    end

    # PATCH/PUT /cost_centers/1 or /cost_centers/1.json
    def update
      respond_to do |format|
        if @cost_center.update(cost_center_params)
          format.html { redirect_to admin_cost_center_path(@cost_center), notice: "Cost center was successfully updated." }
          format.json { render :show, status: :ok, location: @cost_center }
        else
          format.html { render edit_admin_cost_center_path(@cost_center), alert: @cost_center.errors.full_messages.join(". ") }
          format.json { render json: @cost_center.errors, status: :unprocessable_entity }
        end
      end
    end

    # DELETE /cost_centers/1 or /cost_centers/1.json
    def destroy
      @cost_center.update_columns(active: false)

      respond_to do |format|
        format.html { redirect_to admin_cost_centers_path, notice: "Cost center was successfully destroyed." }
        format.json { head :no_content }
      end
    end

    def cost_centers_for_form
      cost_centers = {}
      iterable_cost_centers = CostCenter.accessible_by(current_ability).where(active: true).order(name: :asc)
      iterable_cost_centers.map do |cost_center|
        cost_centers[cost_center.id.to_s] = cost_center.name
      end
      render json: cost_centers.to_json
    end

    def sync_data
      job = CostCenter.delay.sync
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
      def cost_center_params
        params.require(:cost_center).permit(CostCenter.allowed_attributes)
      end

      def set_form_url
        @form_url = params[:action].in?(%w[new create]) ? admin_cost_centers_path : admin_cost_center_path(@cost_center)
      end
  end
end