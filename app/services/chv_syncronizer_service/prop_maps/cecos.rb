module ChvSyncronizerService
  module PropMaps
    class Cecos < ChvSyncronizerService::PropMaps::Base
      attr_accessor *CostCenter.allowed_attributes

      def initialize(props = {})
        map_props_into_attrs(props)
      end

      def map_props_into_attrs(props = {})
        self.name = props['Nombre']
        self.identification = props['Codigo']
        self.description = props['CodigoSap']

        # self.attr = props['CentroCostoId']
        # self.attr = props['EstaActivo']
        # self.attr = props['EstaEliminado']
        # self.attr = props['JefeCentroCostoId']
        # self.attr = props['GerenteId']
        # self.attr = props['CodigoWM']      
      end
    end
  end
end