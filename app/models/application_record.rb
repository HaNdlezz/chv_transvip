class ApplicationRecord < ActiveRecord::Base
  self.abstract_class = true
  include Translatable

  class << self
    def get_random_record
      find(self.pluck(:id).sample)
    end

    def allowed_attributes
      new.attributes.keys.map(&:to_sym)
    end
  end

  def valid_attributes?(*attributes)
    attributes.each do |attribute|
      self.class.validators_on(attribute).each do |validator|
        validator.validate_each(self, attribute, send(attribute))
      end
    end
    errors.none?
  end

  def formated_phone
    method_name =
      if respond_to?(:phone)
        :phone
      elsif responde_to?(:contact_phone)
        :contact_phone
      else
        nil
      end

      ActionController::Base.helpers.number_to_phone(send(method_name)&.gsub(/\D+/, ''), pattern: /(\d{1,4})(\d{4})(\d{4})$/, area_code: true) if method_name
  end
end
