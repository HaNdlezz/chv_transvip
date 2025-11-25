module Translatable
  extend ActiveSupport::Concern

  included do
    class << self
      def translate_enum(field)
        send(field).map do |obj|
          [ I18n.t("activerecord.attributes.#{self.to_s.underscore}.#{field.to_s}.#{obj[0]}"),
            obj[0]
          ]
        end
      end
    end
  end

  def translated(attr)
    I18n.t("activerecord.attributes.#{self.class.name.underscore}.#{attr.to_s.pluralize}.#{send(attr)}")
  end
end
