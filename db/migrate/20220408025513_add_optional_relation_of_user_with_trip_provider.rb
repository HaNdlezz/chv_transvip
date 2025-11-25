class AddOptionalRelationOfUserWithTripProvider < ActiveRecord::Migration[7.0]
  def change
    add_reference :users, :trip_provider, foreign_key: true, optional: true
  end
end
