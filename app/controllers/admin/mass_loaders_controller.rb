module Admin
  class MassLoadersController < AdminController
    before_action :set_entity_kind, only: %i[ new load ]
    before_action :set_mass_loader, only: %i[ new load ]
    skip_before_action :verify_authenticity_token, only: [:load]

    def new; end

    def load
      loaded_entities = []
      @entities.each do |data|
        entity = data[@entity_kind.singularize.to_sym]
        loaded_entities << entity if entity.save
      end
      respond_to do |format|
        if loaded_entities.size > 0
          format.html { redirect_to send("admin_#{@entity_kind}_path", q: { id_in: loaded_entities.pluck(:id) }), success: "Se actualizaron #{loaded_entities.size} #{I18n.t("views.#{@entity_kind}.index")}" }
        else
          format.html { redirect_to admin_mass_loaders_path(entity_kind: @entity_kind), notice: "No se cargaron #{I18n.t("views.#{@entity_kind}.index")}" }
        end
      end
    end

    private

    def set_entity_kind
      redirect_to admin_root_path unless params[:entity_kind]

      @entity_kind = params[:entity_kind]
      @entity_class = eval(@entity_kind.singularize.camelize)
    end

    def set_mass_loader
      @file = params[:mass_load_file] || nil
      @entities =
        if @file
          temp_trs = eval("Importers::#{@entity_class.to_s}").new(file_path: params[:mass_load_file]).validate_data
          raise if temp_trs.blank?

          temp_trs
        else
          []
        end
    rescue StandardError => _e
      redirect_to admin_mass_loaders_path(entity_kind: @entity_kind), notice: 'Ocurrió un error intentando leer el archivo adjunto. Intente con otro archivo.'
    end

    def mass_loader_params
      params.require(:mass_loader).permit(:user_id, :file)
    end
  end
end