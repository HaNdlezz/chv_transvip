class AddSubStatusesToTripRequests < ActiveRecord::Migration[7.0]
  def change
    add_column :trip_requests, :penalty_fee_status, :integer, default: 0
  end
end
