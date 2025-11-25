class BusinessArea < ApplicationRecord
  include Spreadsheetable
  
  class << self
    def allowed_attributes
      BusinessArea.new.attributes.keys.map(&:to_sym)
    end
  
    def filter_sym
      :name_or_code_cont
    end
  end
end
