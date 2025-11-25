class CreateCostCenters < ActiveRecord::Migration[7.0]
  def change
    create_table :cost_centers do |t|
      t.string :name
      t.string :identification
      t.string :description

      t.timestamps
    end
  end
end
