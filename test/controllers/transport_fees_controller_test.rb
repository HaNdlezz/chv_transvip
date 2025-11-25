require "test_helper"

class TransportFeesControllerTest < ActionDispatch::IntegrationTest
  setup do
    @transport_fee = transport_fees(:one)
  end

  test "should get index" do
    get transport_fees_url
    assert_response :success
  end

  test "should get new" do
    get new_transport_fee_url
    assert_response :success
  end

  test "should create transport_fee" do
    assert_difference("TransportFee.count") do
      post transport_fees_url, params: { transport_fee: { commune_id: @transport_fee.commune_id, multi_fee: @transport_fee.multi_fee, sector: @transport_fee.sector, single_fee: @transport_fee.single_fee } }
    end

    assert_redirected_to transport_fee_url(TransportFee.last)
  end

  test "should show transport_fee" do
    get transport_fee_url(@transport_fee)
    assert_response :success
  end

  test "should get edit" do
    get edit_transport_fee_url(@transport_fee)
    assert_response :success
  end

  test "should update transport_fee" do
    patch transport_fee_url(@transport_fee), params: { transport_fee: { commune_id: @transport_fee.commune_id, multi_fee: @transport_fee.multi_fee, sector: @transport_fee.sector, single_fee: @transport_fee.single_fee } }
    assert_redirected_to transport_fee_url(@transport_fee)
  end

  test "should destroy transport_fee" do
    assert_difference("TransportFee.count", -1) do
      delete transport_fee_url(@transport_fee)
    end

    assert_redirected_to transport_fees_url
  end
end
