class CreatePenaltyFees < ActiveRecord::Migration[7.0]
  def change
    create_table :penalty_fees do |t|
      t.references :trip_request, null: false, foreign_key: true
      t.references :user, null: false, foreign_key: true
      t.float :amount, default: 0.0
      t.integer :state, default: 0
      t.integer :source, default: 0

      t.timestamps
    end
  end
end
