class AddRelationFromUserToPassengersAndCostCenters < ActiveRecord::Migration[7.0]
  def change
    add_reference :passengers, :user, foreign_key: true
    add_reference :cost_centers, :user, foreign_key: true
  end
end
