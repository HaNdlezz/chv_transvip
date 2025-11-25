class CreateDrivers < ActiveRecord::Migration[7.0]
  def change
    create_table :drivers do |t|
      t.references :trip_provider, null: false, foreign_key: true
      t.string :full_name
      t.string :dni
      t.string :email
      t.string :phone
      t.string :vehicle_brand
      t.string :vehicle_model
      t.string :vehicle_identification
      t.string :vehicle_description

      t.timestamps
    end
  end
end
