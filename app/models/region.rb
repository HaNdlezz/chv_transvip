class Region < ApplicationRecord
  include Spreadsheetable
  has_many :communes, dependent: :destroy

  class << self
    def allowed_attributes
      Region.new.attributes.keys.map(&:to_sym)
    end

    def translated_availables
      [true, false].map do |obj|
        [ I18n.t("activerecord.attributes.region.availables.#{obj}"),
          obj
        ]
      end
    end

    def filter_sym
      :name_cont
    end
  end

  def translated_available
    available ? I18n.t("activerecord.attributes.region.availables.#{available}") : ''
  end
end
