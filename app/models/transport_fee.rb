class TransportFee < ApplicationRecord
  include Spreadsheetable
  belongs_to :commune

  class << self
    def allowed_attributes
      TransportFee.new.attributes.keys.map(&:to_sym)
    end

    def filter_sym
      :sector_or_commune_name_cont
    end
  end
end
