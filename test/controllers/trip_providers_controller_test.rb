require "test_helper"

class TripProvidersControllerTest < ActionDispatch::IntegrationTest
  setup do
    @trip_provider = trip_providers(:one)
  end

  test "should get index" do
    get trip_providers_url
    assert_response :success
  end

  test "should get new" do
    get new_trip_provider_url
    assert_response :success
  end

  test "should create trip_provider" do
    assert_difference("TripProvider.count") do
      post trip_providers_url, params: { trip_provider: { contact_email: @trip_provider.contact_email, contact_name: @trip_provider.contact_name, contact_phone: @trip_provider.contact_phone, description: @trip_provider.description, name: @trip_provider.name } }
    end

    assert_redirected_to trip_provider_url(TripProvider.last)
  end

  test "should show trip_provider" do
    get trip_provider_url(@trip_provider)
    assert_response :success
  end

  test "should get edit" do
    get edit_trip_provider_url(@trip_provider)
    assert_response :success
  end

  test "should update trip_provider" do
    patch trip_provider_url(@trip_provider), params: { trip_provider: { contact_email: @trip_provider.contact_email, contact_name: @trip_provider.contact_name, contact_phone: @trip_provider.contact_phone, description: @trip_provider.description, name: @trip_provider.name } }
    assert_redirected_to trip_provider_url(@trip_provider)
  end

  test "should destroy trip_provider" do
    assert_difference("TripProvider.count", -1) do
      delete trip_provider_url(@trip_provider)
    end

    assert_redirected_to trip_providers_url
  end
end
