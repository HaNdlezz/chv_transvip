module TripRequestsSanitazer
  extend ActiveSupport::Concern

  included do
    before_action :clear_params, except: %i[ index ]
    before_action :clear_comments, only: %i[ create update ]
    before_action :clear_penalty_fees, only: %i[ create update ]
    before_action :clear_address_params, only: %i[ create update ]

    private

    def clear_params
      params[:q] ||= {}
      params[:q][:address_commune_id_in]&.reject! { |param| param.blank? }
    end

    def clear_comments
      params[:trip_request][:trip_request_comments_attributes].reject! { |index, comment_params| comment_params[:text].blank? } if params[:trip_request] && params[:trip_request][:trip_request_comments_attributes]
    end

    def clear_penalty_fees
      params[:trip_request][:penalty_fees_attributes].reject! { |index, penalty_fees_params| penalty_fees_params[:amount]&.to_f <= 0.0 } if params[:trip_request] && params[:trip_request][:penalty_fees_attributes]
    end

    def clear_address_params
      params[:trip_request][:special_trip_attributes]&.delete(:address_attributes) unless address_filled(params.dig(:trip_request, :special_trip_attributes, :address_attributes)) if params[:trip_request] && params[:trip_request][:special_trip_attributes]
    end

    def address_filled(address_params)
      return false if address_params.blank?

      !address_params[:commune_id].blank? && !address_params[:street].blank? && !address_params[:number].blank?
    end
  end
end