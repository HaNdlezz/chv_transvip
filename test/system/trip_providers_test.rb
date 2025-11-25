require "application_system_test_case"

class TripProvidersTest < ApplicationSystemTestCase
  setup do
    @trip_provider = trip_providers(:one)
  end

  test "visiting the index" do
    visit trip_providers_url
    assert_selector "h1", text: "Trip providers"
  end

  test "should create trip provider" do
    visit trip_providers_url
    click_on "New trip provider"

    fill_in "Contact email", with: @trip_provider.contact_email
    fill_in "Contact name", with: @trip_provider.contact_name
    fill_in "Contact phone", with: @trip_provider.contact_phone
    fill_in "Description", with: @trip_provider.description
    fill_in "Name", with: @trip_provider.name
    click_on "Create Trip provider"

    assert_text "Trip provider was successfully created"
    click_on "Back"
  end

  test "should update Trip provider" do
    visit trip_provider_url(@trip_provider)
    click_on "Edit this trip provider", match: :first

    fill_in "Contact email", with: @trip_provider.contact_email
    fill_in "Contact name", with: @trip_provider.contact_name
    fill_in "Contact phone", with: @trip_provider.contact_phone
    fill_in "Description", with: @trip_provider.description
    fill_in "Name", with: @trip_provider.name
    click_on "Update Trip provider"

    assert_text "Trip provider was successfully updated"
    click_on "Back"
  end

  test "should destroy Trip provider" do
    visit trip_provider_url(@trip_provider)
    click_on "Destroy this trip provider", match: :first

    assert_text "Trip provider was successfully destroyed"
  end
end
