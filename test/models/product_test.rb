require "test_helper"

class ProductTest < ActiveSupport::TestCase
  def build_product(attrs = {})
    Product.new({
      sku: "BRG-001",
      name: "Barang Baru",
      category: categories(:makanan),
      unit: units(:pcs),
      selling_price: 1000,
      tax_rate: 11
    }.merge(attrs))
  end

  test "valid dengan atribut lengkap" do
    assert build_product.valid?
  end

  test "sku dan nama wajib diisi" do
    product = build_product(sku: "", name: "")
    assert_not product.valid?
    assert product.errors.added?(:sku, :blank)
    assert product.errors.added?(:name, :blank)
  end

  test "kategori dan satuan wajib ada" do
    product = build_product(category: nil, unit: nil)
    assert_not product.valid?
    assert product.errors.of_kind?(:category, :blank)
    assert product.errors.of_kind?(:unit, :blank)
  end

  test "sku dirapikan menjadi huruf besar tanpa spasi" do
    assert_equal "BRG-XYZ", build_product(sku: "  brg-xyz ").sku
  end

  test "sku harus unik" do
    product = build_product(sku: "mnm-001")
    assert_not product.valid?
    assert product.errors.of_kind?(:sku, :taken)
  end

  test "barcode kosong disimpan sebagai nil" do
    assert_nil build_product(barcode: "   ").barcode
  end

  test "beberapa produk boleh tanpa barcode" do
    build_product(sku: "A-1", barcode: "").save!
    assert build_product(sku: "A-2", barcode: "").save
  end

  test "barcode harus unik jika diisi" do
    product = build_product(barcode: "8991001000011")
    assert_not product.valid?
    assert product.errors.of_kind?(:barcode, :taken)
  end

  test "harga jual tidak boleh negatif" do
    product = build_product(selling_price: -1)
    assert_not product.valid?
    assert product.errors.of_kind?(:selling_price, :greater_than_or_equal_to)
  end

  test "pajak harus antara 0 dan 100" do
    assert_not build_product(tax_rate: -1).valid?
    assert_not build_product(tax_rate: 101).valid?
    assert build_product(tax_rate: 100).valid?
  end

  test "scope active hanya mengambil produk aktif" do
    assert_includes Product.active, products(:air_mineral)
    assert_not_includes Product.active, products(:teh_botol)
  end
end
