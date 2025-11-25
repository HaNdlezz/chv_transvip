json.extract! passenger, :id, :full_name, :dni, :phone, :email, :gender, :created_at, :updated_at
json.url passenger_url(passenger, format: :json)
