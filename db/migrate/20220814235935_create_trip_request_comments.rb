class CreateTripRequestComments < ActiveRecord::Migration[7.0]
  def change
    create_table :trip_request_comments do |t|
      t.references :trip_request, null: false, foreign_key: true
      t.references :user, null: false, foreign_key: true
      t.string :text

      t.timestamps
    end
  end
end
