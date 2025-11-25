class RenameDepartureTimeToPickupTime < ActiveRecord::Migration[7.0]
  def change
    rename_column :trip_requests, :departure_time, :pickup_time
  end
end
