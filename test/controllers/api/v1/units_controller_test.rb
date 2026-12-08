require "test_helper"

class Api::V1::UnitsControllerTest < ActionDispatch::IntegrationTest
  test "index menampilkan semua satuan" do
    get api_v1_units_url, as: :json

    assert_response :success
    assert_equal Unit.count, json["data"].size
  end

  test "index bisa mencari berdasarkan simbol" do
    get api_v1_units_url, params: { q: "kg" }

    assert_response :success
    assert_equal [ "kg" ], json["data"].map { |u| u["symbol"] }
  end

  test "show menampilkan satu satuan" do
    get api_v1_unit_url(units(:kg)), as: :json

    assert_response :success
    assert_equal "Kilogram", json["data"]["name"]
  end

  test "show mengembalikan 404 jika tidak ditemukan" do
    get api_v1_unit_url(id: 0), as: :json

    assert_response :not_found
  end

  test "create membuat satuan baru" do
    assert_difference("Unit.count", 1) do
      post api_v1_units_url, params: { unit: { name: "Box", symbol: "box" } }, as: :json
    end

    assert_response :created
    assert_equal "box", json["data"]["symbol"]
  end

  test "create mengembalikan 422 jika simbol sudah dipakai" do
    assert_no_difference("Unit.count") do
      post api_v1_units_url, params: { unit: { name: "Pieces 2", symbol: "pcs" } }, as: :json
    end

    assert_response :unprocessable_content
    assert json["errors"].key?("symbol")
  end

  test "update mengubah satuan" do
    unit = units(:liter)
    patch api_v1_unit_url(unit), params: { unit: { name: "Liter Baru" } }, as: :json

    assert_response :success
    assert_equal "Liter Baru", unit.reload.name
  end

  test "destroy menghapus satuan yang tidak dipakai" do
    assert_difference("Unit.count", -1) do
      delete api_v1_unit_url(units(:liter)), as: :json
    end

    assert_response :no_content
  end

  test "destroy menolak satuan yang masih dipakai produk" do
    assert_no_difference("Unit.count") do
      delete api_v1_unit_url(units(:pcs)), as: :json
    end

    assert_response :unprocessable_content
  end
end
