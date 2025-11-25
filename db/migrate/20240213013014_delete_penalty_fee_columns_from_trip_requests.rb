class DeletePenaltyFeeColumnsFromTripRequests < ActiveRecord::Migration[7.0]
  def change
    remove_columns :trip_requests, :penalty_fee
    remove_columns :trip_requests, :penalty_fee_status
  end
end
