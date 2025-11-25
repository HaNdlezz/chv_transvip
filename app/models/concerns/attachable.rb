module Attachable
  extend ActiveSupport::Concern

  included do
    def acceptable_foundament
      return unless foundament.attached?
    
      unless foundament.blob.byte_size <= 1.megabyte
        errors.add(:foundament, "File too big")
      end
    
      acceptable_types = ["image/jpeg", "image/png"]
      unless acceptable_types.include?(foundament.content_type)
        errors.add(:foundament, "must be a JPEG or PNG")
      end
    end
  end
end