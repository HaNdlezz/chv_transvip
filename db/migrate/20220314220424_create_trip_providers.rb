class CreateTripProviders < ActiveRecord::Migration[7.0]
  def change
    create_table :trip_providers do |t|
      t.string :name
      t.string :description
      t.string :contact_name
      t.string :contact_phone
      t.string :contact_email

      t.timestamps
    end
  end
end
