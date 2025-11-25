module Admin
  class UsersController < AdminController
    load_and_authorize_resource

    before_action :set_form_url, only: %i[edit new create update]

    # GET /users or /users.json
    def index
      @q = @users.ransack(params[:q])
      @users = @q.result.page(params[:page]).per(params.dig(:paginator, :per_page) || 20)
      respond_to do |format|
        format.html
        format.csv { send_data User.to_csv(@q.result), filename: "User #{Time.current.strftime('%d-%m-%Y')}.csv" }
        format.xlsx do
          file = User.to_xlsx(@q.result)
          File.open(file, 'r') do |f|
            send_data f.read, filename: "#{I18n.t('activerecord.attributes.user.other')} #{Time.now.strftime('%d-%m-%Y')}.xlsx", type: 'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet'
          end
          File.delete(file) if file
        end
      end
    end

    # GET /users/1 or /users/1.json
    def show
    end

    # GET /users/new
    def new
      @user = User.new
    end

    # GET /users/1/edit
    def edit
    end

    # POST /users or /users.json
    def create
      @user = User.new(user_params)

      respond_to do |format|
        if @user.save
          format.html { redirect_to admin_user_path(@user), notice: "User was successfully created." }
          format.json { render :show, status: :created, location: @user }
        else
          format.html { render new_admin_user_path, alert: @user.errors.full_messages.join(". ") }
          format.json { render json: @user.errors, status: :unprocessable_entity }
        end
      end
    end

    # PATCH/PUT /users/1 or /users/1.json
    def update
      respond_to do |format|
        if @user.update(user_update_params)
          format.html { redirect_to admin_user_path(@user), notice: "User was successfully updated." }
          format.json { render :show, status: :ok, location: @user }
        else
          format.html { redirect_to edit_admin_user_path(@user), alert: @user.errors.full_messages.join(". ") }
          format.json { render json: @user.errors, status: :unprocessable_entity }
        end
      end
    end

    # DELETE /users/1 or /users/1.json
    def destroy
      @user.update_columns(active: false)

      respond_to do |format|
        format.html { redirect_to admin_users_path, notice: "User was successfully destroyed." }
        format.json { head :no_content }
      end
    end

    private
      # Only allow a list of trusted parameters through.
      def user_params
        params.require(:user).permit(User.allowed_attributes)
      end

      def user_update_params
        user_params.delete_if { |k,v| v.blank? && %w[password password_confirmation].include?(k) }
      end

      def set_form_url
        @form_url = params[:action].in?(%w[new create]) ? admin_users_path : admin_user_path(@user)
      end
  end
end