class CreateMassUploads < ActiveRecord::Migration[7.0]
  def change
    create_table :mass_uploads do |t|
      t.references :user, null: false, foreign_key: true

      t.timestamps
    end
  end
end
