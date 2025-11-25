class SiteConfig < ApplicationRecord
  class << self
    def allowed_attributes
      new.attributes.keys.map(&:to_sym)
    end
    
    def default
      first
    end
  end
end
