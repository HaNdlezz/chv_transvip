class CreateTransportFees < ActiveRecord::Migration[7.0]
  def change
    create_table :transport_fees do |t|
      t.string :sector
      t.references :commune, null: false, foreign_key: true
      t.integer :single_fee
      t.integer :multi_fee

      t.timestamps
    end
  end
end
