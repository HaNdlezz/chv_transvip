module Admin
  class TripRequestCommentsController < AdminController
    before_action :set_comment, only: %i[show new edit update]
    before_action :set_form_url, only: %i[edit new create update]

    def show; end

    def new
      @comment = TripRequestComment.new
    end

    def edit; end

    def create
      @comment = TripRequestComment.new(comment_params)
      respond_to do |format|
        if @comment.save
          format.html { redirect_to admin_trip_request_path(@comment.trip_request_id), notice: I18n.t('controllers.trip_request_comments.create.success') }
          format.json { render :show, status: :created, location: @comment }
        else
          format.html { redirect_to admin_trip_request_path(@comment.trip_request_id), notice: I18n.t('controllers.trip_request_comments.create.error') + ": " + @comment.errors.full_messages.join(". ") }
          format.json { render json: @comment.errors, status: :unprocessable_entity }
        end
      end
    end

    def update
      respond_to do |format|
        if @comment.update(comment_params)
          format.html { redirect_to admin_trip_request_path(@comment.trip_request_id), notice: I18n.t('controllers.trip_request_comments.update.success') }
          format.json { render :show, status: :created, location: @comment }
        else
          format.html { redirect_to admin_trip_request_path(@comment.trip_request_id), notice: I18n.t('controllers.trip_request_comments.update.error') }
          format.json { render json: @comment.errors, status: :unprocessable_entity }
        end
      end
    end

    private

    def comment_params
      params.require(:trip_request_comment).permit(TripRequestComment.allowed_attributes)
    end

    def set_comment
      @comment = TripRequestComment.find_by(id: params[:id] || params[:trip_request_comment_id])
    end

    def set_form_url
      @form_url = params[:action].in?(%w[new create]) ? admin_trip_request_comments_path : admin_trip_request_comment_path(@comment)
    end
  end
end