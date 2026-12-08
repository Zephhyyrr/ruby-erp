require "test_helper"

class CategoryTest < ActiveSupport::TestCase
  test "valid dengan nama" do
    assert Category.new(name: "Elektronik").valid?
  end

  test "nama wajib diisi" do
    category = Category.new(name: "")
    assert_not category.valid?
    assert category.errors.added?(:name, :blank)
  end

  test "nama harus unik tanpa memperhatikan huruf besar kecil" do
    category = Category.new(name: "MINUMAN")
    assert_not category.valid?
    assert category.errors.of_kind?(:name, :taken)
  end

  test "punya banyak produk" do
    assert_includes categories(:minuman).products, products(:air_mineral)
  end

  test "tidak bisa dihapus jika masih dipakai produk" do
    category = categories(:minuman)
    assert_not category.destroy
    assert Category.exists?(category.id)
    assert_not_empty category.errors[:base]
  end

  test "bisa dihapus jika tidak dipakai produk" do
    assert_difference("Category.count", -1) do
      categories(:kosong).destroy
    end
  end
end
