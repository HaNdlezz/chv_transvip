class AddIsProviderToTripRequests < ActiveRecord::Migration[7.0]
  def change
    add_column :trip_requests, :provider_request, :boolean, default: false
  end
end
