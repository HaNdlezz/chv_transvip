
class CostCenter < ApplicationRecord
  include Spreadsheetable

  belongs_to :user
  has_many :trip_requests

  validates :name, presence: true

  default_scope -> { where(active: true) }

  class << self
    def allowed_attributes
      CostCenter.new.attributes.keys.map(&:to_sym)
    end

    def filter_sym
      :name_or_identification_or_description_cont
    end

    def sync
      Rake::Task['chv_sync:cecos_extractor'].invoke
    end

    def translated_actives
      [true, false].map do |obj|
        [ I18n.t("activerecord.attributes.cost_center.actives.#{obj}"),
          obj
        ]
      end
    end
  end

  def translated_active
    I18n.t("activerecord.attributes.cost_center.actives.#{active}")
  end

  def shortened_name
    splitted = name.split(" ")
    splitted.map!.with_index do |str, index|
      if index.zero?
        str.upcase
      else
        "#{str[0].upcase}."
      end
    end
    first_mame = splitted[0]
    splitted.delete(first_mame)
    "#{first_mame} #{splitted.join("")}"
  end
end
