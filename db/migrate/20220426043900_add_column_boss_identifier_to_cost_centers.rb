class AddColumnBossIdentifierToCostCenters < ActiveRecord::Migration[7.0]
  def change
    add_column :cost_centers, :boss_identifier, :string
  end
end
