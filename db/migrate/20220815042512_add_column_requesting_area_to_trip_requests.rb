class AddColumnRequestingAreaToTripRequests < ActiveRecord::Migration[7.0]
  def change
    add_column :trip_requests, :requesting_area, :string
  end
end
