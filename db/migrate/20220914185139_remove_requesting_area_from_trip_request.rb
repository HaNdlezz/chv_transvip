class RemoveRequestingAreaFromTripRequest < ActiveRecord::Migration[7.0]
  def change
    remove_column :trip_requests, :requesting_area
  end
end
