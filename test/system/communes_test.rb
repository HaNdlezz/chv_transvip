require "application_system_test_case"

class CommunesTest < ApplicationSystemTestCase
  setup do
    @commune = communes(:one)
  end

  test "visiting the index" do
    visit communes_url
    assert_selector "h1", text: "Communes"
  end

  test "should create commune" do
    visit communes_url
    click_on "New commune"

    check "Available" if @commune.available
    fill_in "Name", with: @commune.name
    fill_in "Region", with: @commune.region_id
    click_on "Create Commune"

    assert_text "Commune was successfully created"
    click_on "Back"
  end

  test "should update Commune" do
    visit commune_url(@commune)
    click_on "Edit this commune", match: :first

    check "Available" if @commune.available
    fill_in "Name", with: @commune.name
    fill_in "Region", with: @commune.region_id
    click_on "Update Commune"

    assert_text "Commune was successfully updated"
    click_on "Back"
  end

  test "should destroy Commune" do
    visit commune_url(@commune)
    click_on "Destroy this commune", match: :first

    assert_text "Commune was successfully destroyed"
  end
end
