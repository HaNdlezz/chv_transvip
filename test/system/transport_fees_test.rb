require "application_system_test_case"

class TransportFeesTest < ApplicationSystemTestCase
  setup do
    @transport_fee = transport_fees(:one)
  end

  test "visiting the index" do
    visit transport_fees_url
    assert_selector "h1", text: "Transport fees"
  end

  test "should create transport fee" do
    visit transport_fees_url
    click_on "New transport fee"

    fill_in "Commune", with: @transport_fee.commune_id
    fill_in "Multi fee", with: @transport_fee.multi_fee
    fill_in "Sector", with: @transport_fee.sector
    fill_in "Single fee", with: @transport_fee.single_fee
    click_on "Create Transport fee"

    assert_text "Transport fee was successfully created"
    click_on "Back"
  end

  test "should update Transport fee" do
    visit transport_fee_url(@transport_fee)
    click_on "Edit this transport fee", match: :first

    fill_in "Commune", with: @transport_fee.commune_id
    fill_in "Multi fee", with: @transport_fee.multi_fee
    fill_in "Sector", with: @transport_fee.sector
    fill_in "Single fee", with: @transport_fee.single_fee
    click_on "Update Transport fee"

    assert_text "Transport fee was successfully updated"
    click_on "Back"
  end

  test "should destroy Transport fee" do
    visit transport_fee_url(@transport_fee)
    click_on "Destroy this transport fee", match: :first

    assert_text "Transport fee was successfully destroyed"
  end
end
