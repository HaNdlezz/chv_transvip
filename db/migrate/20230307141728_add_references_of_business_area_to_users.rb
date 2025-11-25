class AddReferencesOfBusinessAreaToUsers < ActiveRecord::Migration[7.0]
  def change
    add_reference :users, :business_area, foreign_key: true
  end
end
