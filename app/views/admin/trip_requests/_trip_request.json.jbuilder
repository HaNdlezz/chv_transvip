json.extract! trip_request, :id, :passenger_id, :address_id, :cost_center_id, :trip_provider_id, :arrival_time, :scheduled_time, :contact_phone, :contact_email, :created_at, :updated_at
json.url trip_request_url(trip_request, format: :json)
