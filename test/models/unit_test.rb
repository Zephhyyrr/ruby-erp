require "test_helper"

class UnitTest < ActiveSupport::TestCase
  test "valid dengan nama dan simbol" do
    assert Unit.new(name: "Box", symbol: "box").valid?
  end

  test "nama dan simbol wajib diisi" do
    unit = Unit.new
    assert_not unit.valid?
    assert unit.errors.added?(:name, :blank)
    assert unit.errors.added?(:symbol, :blank)
  end

  test "simbol harus unik tanpa memperhatikan huruf besar kecil" do
    unit = Unit.new(name: "Pieces Lain", symbol: "PCS")
    assert_not unit.valid?
    assert unit.errors.of_kind?(:symbol, :taken)
  end

  test "tidak bisa dihapus jika masih dipakai produk" do
    assert_no_difference("Unit.count") do
      units(:pcs).destroy
    end
  end

  test "bisa dihapus jika tidak dipakai produk" do
    assert_difference("Unit.count", -1) do
      units(:liter).destroy
    end
  end
end
