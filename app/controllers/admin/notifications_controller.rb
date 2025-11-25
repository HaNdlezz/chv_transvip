module Admin
  class NotificationsController < AdminController
    before_action :set_notification, only: %i[show]

    def index
      @notifications = current_user.notifications
    end

    def show
      redirect_to admin_root_path unless @notification

      @notification.mark_as_read
      redirect_to @notification.url || admin_root_path
    end

    private

    def set_notification
      @notification = Noticed::Notification.find_by(id: params[:id] || params[:notification_id])
    end
  end
end