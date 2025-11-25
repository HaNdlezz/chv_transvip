module TripRequestsHelper
  def trip_requests_states_by_user
    TripRequest.translate_enum(:states).reject do |translation, str|
      case current_user.primary_role.to_s
      when 'provider'
        %w[created suspended].include? str
      when 'colaborator'
        %w[approved rejected].include? str
      end
    end
  end

  def trip_requests_penalty_fee_status_by_user
    TripRequest.translate_enum(:penalty_fee_statuses).reject do |translation, str|
      case current_user.primary_role.to_s
      when 'provider'
        %w[created suspended].include? str
      when 'colaborator'
        %w[approved rejected].include? str
      else
        %w[approved rejected suspended penalty created].include? str
      end
    end
  end

  def background_class_by_state(trip_request)
    case trip_request.state
    when 'created'
      'light-yellow'
    when 'approved'
      'light-green'
    when 'rejected'
      'light-red'
    when 'suspended'
      'light-blue'
    else
      ''
    end
  end

  def type_of_trip(trip_request)
    if trip_request.special_trip
      'bg-gray-500'
    elsif trip_request.aditional
      'bg-gray-300'
    else
      'bg-gray-200'
    end
  end

  def type_of_trip_string(trip_request)
    if trip_request.special_trip
      t('activerecord.attributes.trip_request.special')
    elsif trip_request.aditional
      t('activerecord.attributes.trip_request.aditional')
    else
      t('activerecord.attributes.trip_request.normal')
    end
  end

  def type_of_user(trip_request)
    user = trip_request.user
    if user.is_admin?
      'bg-yellow-300'
    elsif user.is_colaborator?
      'bg-green-400'
    elsif user.is_provider?
      'bg-orange-200'
    else
      'bg-gray-200'
    end
  end

  def type_of_user_string(trip_request)
    user = trip_request.user
    if user.is_admin?
      t('activerecord.attributes.user.roles.admin')
    elsif user.is_colaborator?
      t('activerecord.attributes.user.roles.colaborator')
    elsif user.is_provider?
      t('activerecord.attributes.user.roles.provider')
    else
      t('activerecord.attributes.user.roles.visit')
    end
  end
end
