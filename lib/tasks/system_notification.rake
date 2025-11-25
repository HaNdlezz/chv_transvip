namespace :system_notification do
  desc 'Task to notify providers about trip_request batch for next day'
  task time_threshold_batch: :environment do
    offset = Time.now.in_time_zone(Time.zone.name).utc_offset / 3600
    calendar = Business::Calendar.load("#{Date.current.year}")
    last_business_day = DateTime.parse(calendar.roll_backward(Date.today).strftime("%A, %d %B %Y 19:00 #{offset}"))
    next_business_day = DateTime.parse(calendar.add_business_days(Date.today, 1).strftime("%A, %d %B %Y 19:00 #{offset}"))
    TripRequest.where(scheduled_time: last_business_day..next_business_day).group_by { |tr| tr.trip_provider }.each do |prov, trs|
      file = Exporters::TripRequest.to_xlsx(trs)
      TripRequest.notify_time_threshold_trip_requests_batch(prov, file, next_business_day.strftime('%d-%m-%Y'))
    end
  end
end