require "test_helper"

class TripRequestsControllerTest < ActionDispatch::IntegrationTest
  setup do
    @trip_request = trip_requests(:one)
  end

  test "should get index" do
    get trip_requests_url
    assert_response :success
  end

  test "should get new" do
    get new_trip_request_url
    assert_response :success
  end

  test "should create trip_request" do
    assert_difference("TripRequest.count") do
      post trip_requests_url, params: { trip_request: { address_id: @trip_request.address_id, arrival_time: @trip_request.arrival_time, contact_email: @trip_request.contact_email, contact_phone: @trip_request.contact_phone, cost_center_id: @trip_request.cost_center_id, scheduled_time: @trip_request.scheduled_time, passenger_id: @trip_request.passenger_id, trip_provider_id: @trip_request.trip_provider_id } }
    end

    assert_redirected_to trip_request_url(TripRequest.last)
  end

  test "should show trip_request" do
    get trip_request_url(@trip_request)
    assert_response :success
  end

  test "should get edit" do
    get edit_trip_request_url(@trip_request)
    assert_response :success
  end

  test "should update trip_request" do
    patch trip_request_url(@trip_request), params: { trip_request: { address_id: @trip_request.address_id, arrival_time: @trip_request.arrival_time, contact_email: @trip_request.contact_email, contact_phone: @trip_request.contact_phone, cost_center_id: @trip_request.cost_center_id, scheduled_time: @trip_request.scheduled_time, passenger_id: @trip_request.passenger_id, trip_provider_id: @trip_request.trip_provider_id } }
    assert_redirected_to trip_request_url(@trip_request)
  end

  test "should destroy trip_request" do
    assert_difference("TripRequest.count", -1) do
      delete trip_request_url(@trip_request)
    end

    assert_redirected_to trip_requests_url
  end
end
