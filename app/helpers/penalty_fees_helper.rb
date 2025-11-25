module PenaltyFeesHelper
  def map_user_to_source(source = nil)
    (source.blank? ? current_user : source).has_role?(:provider) ? :provider : :chv
  end

  def penalty_fee_states_by_user
    PenaltyFee.translate_enum(:states).reject do |translation, str|
      case current_user.primary_role.to_s
      when 'provider'
        %w[].include? str
      when 'colaborator'
        %w[].include? str
      else
        %w[].include? str
      end
    end
  end

  def penalty_fee_reason_by_user
  end
end