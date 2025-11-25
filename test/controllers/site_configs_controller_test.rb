require "test_helper"

class SiteConfigsControllerTest < ActionDispatch::IntegrationTest
  setup do
    @site_config = site_configs(:one)
  end

  test "should get index" do
    get site_configs_url
    assert_response :success
  end

  test "should get new" do
    get new_site_config_url
    assert_response :success
  end

  test "should create site_config" do
    assert_difference("SiteConfig.count") do
      post site_configs_url, params: { site_config: { main_description: @site_config.main_description, main_title: @site_config.main_title } }
    end

    assert_redirected_to site_config_url(SiteConfig.last)
  end

  test "should show site_config" do
    get site_config_url(@site_config)
    assert_response :success
  end

  test "should get edit" do
    get edit_site_config_url(@site_config)
    assert_response :success
  end

  test "should update site_config" do
    patch site_config_url(@site_config), params: { site_config: { main_description: @site_config.main_description, main_title: @site_config.main_title } }
    assert_redirected_to site_config_url(@site_config)
  end

  test "should destroy site_config" do
    assert_difference("SiteConfig.count", -1) do
      delete site_config_url(@site_config)
    end

    assert_redirected_to site_configs_url
  end
end
