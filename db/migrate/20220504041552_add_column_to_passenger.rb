class AddColumnToPassenger < ActiveRecord::Migration[7.0]
  def change
    add_column :passengers, :external, :boolean, default: false
  end
end
