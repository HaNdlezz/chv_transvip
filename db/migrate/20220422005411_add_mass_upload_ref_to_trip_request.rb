class AddMassUploadRefToTripRequest < ActiveRecord::Migration[7.0]
  def change
    add_reference :trip_requests, :mass_upload, null: true, foreign_key: true
  end
end
