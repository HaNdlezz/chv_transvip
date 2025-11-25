class AddColumnTripTypeForTripRequests < ActiveRecord::Migration[7.0]
  def change
    add_column :trip_requests, :trip_type, :integer, default: 0
  end
end
