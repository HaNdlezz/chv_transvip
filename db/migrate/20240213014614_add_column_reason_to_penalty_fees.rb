class AddColumnReasonToPenaltyFees < ActiveRecord::Migration[7.0]
  def change
    add_column :penalty_fees, :reason, :integer, default: 0
  end
end
