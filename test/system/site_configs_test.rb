require "application_system_test_case"

class SiteConfigsTest < ApplicationSystemTestCase
  setup do
    @site_config = site_configs(:one)
  end

  test "visiting the index" do
    visit site_configs_url
    assert_selector "h1", text: "Site configs"
  end

  test "should create site config" do
    visit site_configs_url
    click_on "New site config"

    fill_in "Main description", with: @site_config.main_description
    fill_in "Main title", with: @site_config.main_title
    click_on "Create Site config"

    assert_text "Site config was successfully created"
    click_on "Back"
  end

  test "should update Site config" do
    visit site_config_url(@site_config)
    click_on "Edit this site config", match: :first

    fill_in "Main description", with: @site_config.main_description
    fill_in "Main title", with: @site_config.main_title
    click_on "Update Site config"

    assert_text "Site config was successfully updated"
    click_on "Back"
  end

  test "should destroy Site config" do
    visit site_config_url(@site_config)
    click_on "Destroy this site config", match: :first

    assert_text "Site config was successfully destroyed"
  end
end
