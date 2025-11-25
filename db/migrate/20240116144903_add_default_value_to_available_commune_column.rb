class AddDefaultValueToAvailableCommuneColumn < ActiveRecord::Migration[7.0]
  def up
    change_column :communes, :available, :boolean, default: true
    Commune.unscoped.update_all(available: true)
  end

  def down
    change_column :communes, :available, :boolean
    Commune.unscoped.update_all(available: nil)
  end
end
