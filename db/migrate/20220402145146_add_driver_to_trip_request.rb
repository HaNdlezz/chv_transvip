class AddDriverToTripRequest < ActiveRecord::Migration[7.0]
  def change
    add_reference :trip_requests, :driver, foreign_key: true
  end
end
