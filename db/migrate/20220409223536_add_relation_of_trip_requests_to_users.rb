class AddRelationOfTripRequestsToUsers < ActiveRecord::Migration[7.0]
  def change
    add_reference :trip_requests, :user, foreign_key: true
  end
end
