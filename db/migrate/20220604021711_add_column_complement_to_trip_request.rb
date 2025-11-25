class AddColumnComplementToTripRequest < ActiveRecord::Migration[7.0]
  def change
    add_column :trip_requests, :provider_complement, :string
  end
end
