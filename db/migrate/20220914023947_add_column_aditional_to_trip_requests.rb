class AddColumnAditionalToTripRequests < ActiveRecord::Migration[7.0]
  def change
    add_column :trip_requests, :aditional, :boolean, default: false
  end
end
