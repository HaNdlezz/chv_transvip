class AddBossIdToUsers < ActiveRecord::Migration[7.0]
  def change
    add_column :passengers, :boss_identifier, :string
    add_column :passengers, :charge_description, :string
    add_column :passengers, :unit, :string
    add_column :passengers, :unit_description, :string
  end
end
