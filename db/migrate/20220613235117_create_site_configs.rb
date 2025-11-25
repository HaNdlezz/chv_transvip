class CreateSiteConfigs < ActiveRecord::Migration[7.0]
  def change
    create_table :site_configs do |t|
      t.string :main_title
      t.string :main_description

      t.timestamps
    end
  end
end
