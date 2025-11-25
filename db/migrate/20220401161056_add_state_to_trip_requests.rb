class AddStateToTripRequests < ActiveRecord::Migration[7.0]
  def change
    add_column :trip_requests, :state, :integer, default: 0
  end
end
