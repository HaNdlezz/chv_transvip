# User's role may containe some of the list:
# admin colaborator provider visit
class User < ApplicationRecord
  rolify
  include Spreadsheetable
  # LDAP exclusive devise config
  # only uncomment when ldap gem is successfully configured
  ###
  # devise authentication_keys: [:username]
  # Include default devise modules. Others available are:
  # :confirmable, :lockable, :timeoutable, :trackable, :registerable and :omniauthable
  ###
  devise :database_authenticatable, :registerable,
         :recoverable, :rememberable, :validatable,
         :trackable #, :ldap_authenticatable

  has_many :passengers, dependent: :destroy
  has_many :cost_centers, dependent: :destroy
  has_many :trip_requests, dependent: :destroy
  has_many :notifications, as: :recipient, dependent: :destroy, class_name: "Noticed::Notification"
  belongs_to :trip_provider, optional: true
  belongs_to :business_area, optional: true

  validates_length_of :username, maximum: 50
  validates :email, format: { with: URI::MailTo::EMAIL_REGEXP,
    message: I18n.t('activerecord.errors.user.email_format') }

  after_create :add_default_role
  after_save :check_roles
  after_save :check_boss_identifier

  default_scope -> { where(active: true) }

  class << self
    def downloable_attributes
      User.new.attributes.keys.map(&:to_sym)
    end

    def allowed_attributes
      User.new.attributes.keys.map(&:to_sym) + [
        :password,
        :password_confirmation,
        :role_ids
      ]
    end

    def filter_sym
      :email_or_username_cont
    end

    def translated_actives
      [true, false].map do |obj|
        [ I18n.t("activerecord.attributes.cost_center.actives.#{obj}"),
          obj
        ]
      end
    end

    def chv
      User.all.select { |user| !user.has_role? :provider }
    end
    
    def providers
      User.all.select { |user| user.has_role? :provider }
    end
  end

  def translated_roles
    return '' if role_ids.blank?

    roles.map { |role| I18n.t("activerecord.attributes.user.roles.#{role.name}") }.join(' - ')
  end

  def primary_role
    roles.first&.name
  end

  def default_sidebar
    "layouts/body_lines/admin/sidebar/#{primary_role || 'visit'}"
  end

  def capitalized_name
    full_name.gsub(/\S+/, &:capitalize)
  end

  def default_name
    (username.blank? ? email : username) || full_name
  end
  
  def check_boss_identifier
    update_columns(boss_identifier: (dni.split('-')[0] || dni.split('-')[1]).gsub(/\D/, '').to_i) if dni.class == String && !dni.blank?
  end

  def translated_active
    I18n.t("activerecord.attributes.cost_center.actives.#{active}")
  end

  def shortened_name
    splitted = capitalized_name.split(" ")
    splitted.map!.with_index do |str, index|
      if index.zero?
        str.capitalize
      else
        "#{str[0].upcase}."
      end
    end
    first_mame = splitted[0]
    splitted.delete(first_mame)
    "#{first_mame} #{splitted.join("")}"
  end

  def active_for_authentication?
    #remember to call the super
    #then put our own check to determine "active" state using 
    #our own "is_active" column
    super and self.active?
  end

  %w[ admin colaborator provider visit ].each do |type_of_user|
    define_method "is_#{type_of_user}?" do
      public_send('primary_role')&.to_s == type_of_user
    end 
  end

  private

  def check_roles
    if role_ids.blank?
      add_default_role
    else
      roles.reject { |role| role.id == roles.last.id }.each { |role| remove_role role.name.to_sym } if role_ids.size > 1
    end
  end

  def add_default_role
    add_role(:visit) unless primary_role
  end
end
