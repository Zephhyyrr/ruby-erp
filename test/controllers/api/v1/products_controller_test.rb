require "test_helper"

class Api::V1::ProductsControllerTest < ActionDispatch::IntegrationTest
  def valid_params
    {
      product: {
        sku: "atk-001",
        name: "Pulpen Hitam",
        category_id: categories(:makanan).id,
        unit_id: units(:pcs).id,
        selling_price: 2500,
        tax_rate: 11
      }
    }
  end

  test "index menampilkan produk beserta kategori dan satuan" do
    get api_v1_products_url, as: :json

    assert_response :success
    assert_equal Product.count, json["data"].size

    air = json["data"].find { |p| p["sku"] == "MNM-001" }
    assert_equal({ "id" => categories(:minuman).id, "name" => "Minuman" }, air["category"])
    assert_equal "pcs", air["unit"]["symbol"]
  end

  test "index bisa mencari berdasarkan nama, sku, atau barcode" do
    get api_v1_products_url, params: { q: "beras" }
    assert_equal [ "MKN-001" ], json["data"].map { |p| p["sku"] }

    get api_v1_products_url, params: { q: "mnm-002" }
    assert_equal [ "MNM-002" ], json["data"].map { |p| p["sku"] }

    get api_v1_products_url, params: { q: "8991001000011" }
    assert_equal [ "MNM-001" ], json["data"].map { |p| p["sku"] }
  end

  test "index bisa difilter berdasarkan kategori" do
    get api_v1_products_url, params: { category_id: categories(:makanan).id }

    assert_equal [ "MKN-001" ], json["data"].map { |p| p["sku"] }
  end

  test "index bisa difilter berdasarkan status aktif" do
    get api_v1_products_url, params: { active: "false" }

    assert_equal [ "MNM-002" ], json["data"].map { |p| p["sku"] }
  end

  test "show menampilkan satu produk" do
    get api_v1_product_url(products(:beras)), as: :json

    assert_response :success
    assert_equal "Beras Premium", json["data"]["name"]
    assert_equal "kg", json["data"]["unit"]["symbol"]
  end

  test "show mengembalikan 404 jika tidak ditemukan" do
    get api_v1_product_url(id: 0), as: :json

    assert_response :not_found
  end

  test "create membuat produk baru" do
    assert_difference("Product.count", 1) do
      post api_v1_products_url, params: valid_params, as: :json
    end

    assert_response :created
    assert_equal "ATK-001", json["data"]["sku"]
    assert_equal "Makanan", json["data"]["category"]["name"]
  end

  test "create mengembalikan 422 jika data tidak valid" do
    params = valid_params.deep_merge(product: { sku: "", selling_price: -1 })

    assert_no_difference("Product.count") do
      post api_v1_products_url, params: params, as: :json
    end

    assert_response :unprocessable_content
    assert json["errors"].key?("sku")
    assert json["errors"].key?("selling_price")
  end

  test "create mengembalikan 422 jika kategori tidak ada" do
    params = valid_params.deep_merge(product: { category_id: 0 })

    post api_v1_products_url, params: params, as: :json

    assert_response :unprocessable_content
    assert json["errors"].key?("category")
  end

  test "create mengabaikan kolom yang tidak diizinkan" do
    params = valid_params.deep_merge(product: { id: 999_999 })

    post api_v1_products_url, params: params, as: :json

    assert_response :created
    assert_not_equal 999_999, json["data"]["id"]
  end

  test "update mengubah produk" do
    product = products(:beras)
    patch api_v1_product_url(product), params: { product: { selling_price: 16000 } }, as: :json

    assert_response :success
    assert_equal 16000, product.reload.selling_price
  end

  test "update mengembalikan 422 jika sku bentrok" do
    patch api_v1_product_url(products(:beras)), params: { product: { sku: "MNM-001" } }, as: :json

    assert_response :unprocessable_content
  end

  test "destroy menghapus produk" do
    assert_difference("Product.count", -1) do
      delete api_v1_product_url(products(:teh_botol)), as: :json
    end

    assert_response :no_content
  end
end
