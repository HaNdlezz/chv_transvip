# frozen_string_literal: true

class Ability
  include CanCan::Ability

  def initialize(user)
    user ||= User.new
    
    can([:read, :update], User, id: user.id)

    return if user.has_role?(:visit)

    if user.has_role?(:provider)
      can([:manage], TripRequest, trip_provider_id: user.trip_provider_id)
      can([:read], TripProvider, id: user.trip_provider_id)
      can([:read, :communes_for_address_form], Commune)
      can(:read, Region)
      can([:manage, :drivers_for_form], Driver, trip_provider_id: user.trip_provider_id)
      can([:read, :cost_centers_for_form], CostCenter)
      can([:read, :passengers_for_address_form], Passenger)
      return
    end

    return unless %w[colaborator admin].include?(user.primary_role)

    boss_identifier = user.boss_identifier.blank? ? 'none' : user.boss_identifier

    can([:manage, :acceptance], TripRequest, user_id: user.id)
    can(:manage, MassUpload)
    # can([:read, :cost_centers_for_form], CostCenter, boss_identifier: boss_identifier)
    can([:read, :cost_centers_for_form], CostCenter)
    can([:manage, :passengers_for_address_form], Passenger, boss_identifier: boss_identifier)
    can([:read, :drivers_for_form], Driver)
    can(:read, Address)
    can(:read, TripProvider)
    can([:read, :communes_for_address_form], Commune)
    can(:read, Region)
    can(:read, User)

    return unless user.has_role?(:admin)

    can(:manage, :all)
  end
end
