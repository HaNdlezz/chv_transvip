class CreateBusinessAreas < ActiveRecord::Migration[7.0]
  def change
    create_table :business_areas do |t|
      t.string :code
      t.string :name
      t.string :description

      t.timestamps
    end
  end
end
