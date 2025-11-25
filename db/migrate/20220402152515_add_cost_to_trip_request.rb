class AddCostToTripRequest < ActiveRecord::Migration[7.0]
  def change
    add_column :trip_requests, :cost, :float, default: 0.0
  end
end
