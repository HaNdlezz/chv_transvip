class AddSpecialMarkupToTripRequests < ActiveRecord::Migration[7.0]
  def change
    add_column :trip_requests, :special, :boolean, default: false
  end
end
