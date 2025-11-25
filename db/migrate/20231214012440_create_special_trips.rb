class CreateSpecialTrips < ActiveRecord::Migration[7.0]
  def change
    create_table :special_trips do |t|
      t.references :trip_request, null: false, foreign_key: true
      t.references :address, null: false, foreign_key: true
      t.boolean :comeback, null: false, default: false
      t.integer :companions, default: 0
      t.integer :service, default: 0
      t.integer :vehicle, default: 0

      t.timestamps
    end
  end
end
