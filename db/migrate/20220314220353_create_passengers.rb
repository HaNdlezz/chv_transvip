class CreatePassengers < ActiveRecord::Migration[7.0]
  def change
    create_table :passengers do |t|
      t.string :full_name
      t.string :dni
      t.string :phone
      t.string :email
      t.integer :gender

      t.timestamps
    end
  end
end
