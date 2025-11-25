class Role < ApplicationRecord
  has_and_belongs_to_many :users, :join_table => :users_roles
  
  belongs_to :resource,
             :polymorphic => true,
             :optional => true
  

  validates :resource_type,
            :inclusion => { :in => Rolify.resource_types },
            :allow_nil => true

  scopify

  class << self
    def translated
      all.map do |role|
        [
          I18n.t("activerecord.attributes.user.roles.#{role.name}"),
          role.id
        ]
      end
    end
  end
end
