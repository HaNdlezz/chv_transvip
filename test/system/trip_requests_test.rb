require "application_system_test_case"

class TripRequestsTest < ApplicationSystemTestCase
  setup do
    @trip_request = trip_requests(:one)
  end

  test "visiting the index" do
    visit trip_requests_url
    assert_selector "h1", text: "Trip requests"
  end

  test "should create trip request" do
    visit trip_requests_url
    click_on "New trip request"

    fill_in "Address", with: @trip_request.address_id
    fill_in "Arrival time", with: @trip_request.arrival_time
    fill_in "Contact email", with: @trip_request.contact_email
    fill_in "Contact phone", with: @trip_request.contact_phone
    fill_in "Cost center", with: @trip_request.cost_center_id
    fill_in "Scheduled time", with: @trip_request.scheduled_time
    fill_in "Passenger", with: @trip_request.passenger_id
    fill_in "Trip provider", with: @trip_request.trip_provider_id
    click_on "Create Trip request"

    assert_text "Trip request was successfully created"
    click_on "Back"
  end

  test "should update Trip request" do
    visit trip_request_url(@trip_request)
    click_on "Edit this trip request", match: :first

    fill_in "Address", with: @trip_request.address_id
    fill_in "Arrival time", with: @trip_request.arrival_time
    fill_in "Contact email", with: @trip_request.contact_email
    fill_in "Contact phone", with: @trip_request.contact_phone
    fill_in "Cost center", with: @trip_request.cost_center_id
    fill_in "Scheduled time", with: @trip_request.scheduled_time
    fill_in "Passenger", with: @trip_request.passenger_id
    fill_in "Trip provider", with: @trip_request.trip_provider_id
    click_on "Update Trip request"

    assert_text "Trip request was successfully updated"
    click_on "Back"
  end

  test "should destroy Trip request" do
    visit trip_request_url(@trip_request)
    click_on "Destroy this trip request", match: :first

    assert_text "Trip request was successfully destroyed"
  end
end
