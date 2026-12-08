puts "Membuat satuan..."
pcs = Unit.find_or_create_by!(symbol: "pcs") { |u| u.name = "Pieces" }
kg  = Unit.find_or_create_by!(symbol: "kg")  { |u| u.name = "Kilogram" }
box = Unit.find_or_create_by!(symbol: "box") { |u| u.name = "Box" }

puts "Membuat kategori..."
minuman    = Category.find_or_create_by!(name: "Minuman")
makanan    = Category.find_or_create_by!(name: "Makanan")
alat_tulis = Category.find_or_create_by!(name: "Alat Tulis")

puts "Membuat produk..."
[
  { sku: "MNM-001", name: "Air Mineral 600ml", category: minuman,    unit: pcs, selling_price: 4_000,  tax_rate: 11 },
  { sku: "MNM-002", name: "Teh Botol 350ml",   category: minuman,    unit: pcs, selling_price: 6_500,  tax_rate: 11 },
  { sku: "MKN-001", name: "Beras Premium",     category: makanan,    unit: kg,  selling_price: 15_000, tax_rate: 0 },
  { sku: "ATK-001", name: "Pulpen Hitam",      category: alat_tulis, unit: box, selling_price: 25_000, tax_rate: 11 }
].each do |attrs|
  Product.find_or_create_by!(sku: attrs[:sku]) do |product|
    product.assign_attributes(attrs.except(:sku))
  end
end

puts "Selesai: #{Unit.count} satuan, #{Category.count} kategori, #{Product.count} produk."
