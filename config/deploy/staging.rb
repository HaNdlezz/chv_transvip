server '3.145.149.153:22', user: 'deploy', roles: %w[app db worker], primary: true
#server 'db_server:22', :db

#Application settings
# set :rails_env, "staging"
set :rails_env, 'staging'
set :branch,        :staging
# set :app_stage, "chv_transvip"
set :deploy_to, "/home/deploy/chv_transvip"
# set :sidekiq_pid, File.join(shared_path, 'pids', 'sidekiq.pid')

#Database settings
set :database_adapter, "postgresql"
set :database_pool, "25"
