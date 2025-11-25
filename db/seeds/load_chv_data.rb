require 'rake'
# CHVTransvip::Application.load_tasks

%w[
  passenger_data_load
  cost_center_data_load
  business_area_data_load
  cost_center_data_load_v2
  driver_data_load
  cost_center_data_load_v3
  new_passengers_data
  load_transport_fees
].each do |task_name|
  begin
    Rake::Task["chv_data_load:#{task_name}"].invoke
  rescue StandardError => _e
    puts "Task #{task_name} don't found"
  end
end