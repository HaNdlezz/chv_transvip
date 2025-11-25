module ChvSyncronizerService
  module PropMaps
    class Base
      def initialize(props = {})
        map_props_into_attrs(props)
      end

      def map_props_into_attrs(props = {})
      end

      def to_h
        JSON.parse(to_json)
      end
    end
  end
end