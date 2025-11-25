class AddColumnsToUsers < ActiveRecord::Migration[7.0]
  def change
    add_column :users, :dni, :string
    add_column :users, :boss_identifier, :string
    add_column :users, :full_name, :string
  end
end
