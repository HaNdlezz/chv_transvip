json.extract! site_config, :id, :main_title, :main_description, :created_at, :updated_at
json.url site_config_url(site_config, format: :json)
