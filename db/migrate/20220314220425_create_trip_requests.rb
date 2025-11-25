class CreateTripRequests < ActiveRecord::Migration[7.0]
  def change
    create_table :trip_requests do |t|
      t.references :passenger, null: false, foreign_key: true
      t.references :address, null: false, foreign_key: true
      t.references :cost_center, null: false, foreign_key: true
      t.references :trip_provider, null: false, foreign_key: true
      t.datetime :arrival_time
      t.datetime :departure_time
      t.string :contact_phone
      t.string :contact_email

      t.timestamps
    end
  end
end
