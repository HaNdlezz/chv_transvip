current_year = Date.current.year

def load_calendar(year)
  Business::Calendar.load_paths = ["lib/calendars", {"#{year}": {"working_days": ["monday", "tuesday", "wednesday", "thursday", "friday"]}}]
  calendar = Business::Calendar.load("#{year}")
end

begin
  load_calendar(current_year)
rescue StandardError => _e
  current_year = current_year - 1
  load_calendar(current_year)
end
