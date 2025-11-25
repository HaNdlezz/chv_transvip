module Admin
  class SiteConfigsController < ApplicationController
    load_and_authorize_resource
    before_action :set_form_url, only: %i[edit new create update]

    # GET /site_configs/1 or /site_configs/1.json
    def show
    end

    # GET /site_configs/1/edit
    def edit
    end

    # PATCH/PUT /site_configs/1 or /site_configs/1.json
    def update
      respond_to do |format|
        if @site_config.update(site_config_params)
          format.html { redirect_to admin_site_config_path(@site_config), notice: "site_config was successfully updated." }
          format.json { render :show, status: :ok, location: @site_config }
        else
          format.html { render edit_admin_site_config_path(@site_config), alert: @site_config.errors.full_messages.join(". ") }
          format.json { render json: @site_config.errors, status: :unprocessable_entity }
        end
      end
    end

    private
      # Only allow a list of trusted parameters through.
      def site_config_params
        params.require(:site_config).permit(SiteConfig.allowed_attributes)
      end

      def set_form_url
        @form_url = params[:action].in?(%w[new create]) ? admin_site_configs_path : admin_site_config_path(@site_config)
      end
  end
end
