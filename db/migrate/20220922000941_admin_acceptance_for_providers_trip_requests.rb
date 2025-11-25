class AdminAcceptanceForProvidersTripRequests < ActiveRecord::Migration[7.0]
  def change
    add_column :trip_requests, :acceptance, :boolean, default: false
  end
end
