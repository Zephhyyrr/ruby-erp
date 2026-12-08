require "test_helper"

class Api::V1::CategoriesControllerTest < ActionDispatch::IntegrationTest
  test "index menampilkan semua kategori urut nama" do
    get api_v1_categories_url, as: :json

    assert_response :success
    assert_equal Category.order(:name).pluck(:name), json["data"].map { |c| c["name"] }
    assert_equal Category.count, json["meta"]["total"]
  end

  test "index bisa mencari berdasarkan nama" do
    get api_v1_categories_url, params: { q: "minum" }

    assert_response :success
    assert_equal [ "Minuman" ], json["data"].map { |c| c["name"] }
  end

  test "index mendukung pagination" do
    get api_v1_categories_url, params: { per_page: 2, page: 2 }

    assert_response :success
    assert_equal 1, json["data"].size
    assert_equal({ "page" => 2, "per_page" => 2, "total" => 3 }, json["meta"])
  end

  test "show menampilkan satu kategori" do
    get api_v1_category_url(categories(:minuman)), as: :json

    assert_response :success
    assert_equal "Minuman", json["data"]["name"]
  end

  test "show mengembalikan 404 jika tidak ditemukan" do
    get api_v1_category_url(id: 0), as: :json

    assert_response :not_found
    assert_equal "Data tidak ditemukan", json["error"]
  end

  test "create membuat kategori baru" do
    assert_difference("Category.count", 1) do
      post api_v1_categories_url, params: { category: { name: "Elektronik" } }, as: :json
    end

    assert_response :created
    assert_equal "Elektronik", json["data"]["name"]
  end

  test "create mengembalikan 422 jika tidak valid" do
    assert_no_difference("Category.count") do
      post api_v1_categories_url, params: { category: { name: "" } }, as: :json
    end

    assert_response :unprocessable_content
    assert json["errors"].key?("name")
  end

  test "create mengembalikan 400 jika parameter tidak lengkap" do
    post api_v1_categories_url, params: { nama: "x" }, as: :json

    assert_response :bad_request
  end

  test "update mengubah kategori" do
    category = categories(:kosong)
    patch api_v1_category_url(category), params: { category: { name: "Perabot" } }, as: :json

    assert_response :success
    assert_equal "Perabot", category.reload.name
  end

  test "update mengembalikan 422 jika nama sudah dipakai" do
    patch api_v1_category_url(categories(:kosong)), params: { category: { name: "Minuman" } }, as: :json

    assert_response :unprocessable_content
  end

  test "destroy menghapus kategori yang tidak dipakai" do
    assert_difference("Category.count", -1) do
      delete api_v1_category_url(categories(:kosong)), as: :json
    end

    assert_response :no_content
  end

  test "destroy menolak kategori yang masih dipakai produk" do
    assert_no_difference("Category.count") do
      delete api_v1_category_url(categories(:minuman)), as: :json
    end

    assert_response :unprocessable_content
    assert json["errors"].key?("base")
  end
end
