module ChvSyncronizerService
  module Entities
    class CostCenter < ChvSyncronizerService::Base
      def initialize(props = {})
        super(props)
        self.data_table = props[:cecos_table] || Rails.application.credentials.dig(Rails.env.to_sym, :chv_data_tables, :cecos_table)
      end
    end
  end
end