class ApplicationController < ActionController::Base
  before_action :configure_permitted_parameters, if: :devise_controller?
  before_action :redirect_if_logged_in
  helper PaginationHelper
  helper ErrorsHelper
  include ExceptionHandler
  add_flash_types :success
  # rescue_from DeviseLdapAuthenticatable::LdapException do |exception|
  #   render text: exception, :status => 500
  # end

  def after_sign_in_path_for(resource)
    stored_location_for(resource) ||
    if resource.is_a?(User)
      admin_root_path
    else
      super(resource)
    end
  end

  def after_sign_out_path_for(resource)
    super(resource)
    # home_path
  end

  protected

  def redirect_if_logged_in
    if user_signed_in? && !params[:controller].include?('admin') && !params[:controller].include?('sessions') && !params[:action] == 'destroy'
      redirect_to admin_root_path
    end
  end

  def configure_permitted_parameters
    devise_parameter_sanitizer.permit(:sign_up, keys: User.allowed_attributes)
    devise_parameter_sanitizer.permit(:user_update, keys: User.allowed_attributes)
  end
end
