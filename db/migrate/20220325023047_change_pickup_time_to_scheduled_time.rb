class ChangePickupTimeToScheduledTime < ActiveRecord::Migration[7.0]
  def change
    rename_column :trip_requests, :pickup_time, :scheduled_time
  end
end
