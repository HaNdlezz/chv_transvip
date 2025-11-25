class AddColumnActiveForModels < ActiveRecord::Migration[7.0]
  def change
    add_column :users, :active, :boolean, default: true
    add_column :passengers, :active, :boolean, default: true
    add_column :cost_centers, :active, :boolean, default: true
    add_column :drivers, :active, :boolean, default: true
    add_column :trip_providers, :active, :boolean, default: true
  end
end
