module ChvSyncronizerService
  module Entities
    class Employee < ChvSyncronizerService::Base
      def initialize(props = {})
        super(props)
        self.data_table = props[:passengers_table] || Rails.application.credentials.dig(Rails.env.to_sym, :chv_data_tables, :passengers_table)
      end
    end
  end
end