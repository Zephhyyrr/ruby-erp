class CreateProducts < ActiveRecord::Migration[8.1]
  def change
    create_table :products do |t|
      t.string :sku, null: false
      t.string :name, null: false
      t.string :barcode
      t.text :description

      t.references :category, null: false, foreign_key: true
      t.references :unit, null: false, foreign_key: true

      t.decimal :selling_price, precision: 14, scale: 2, null: false, default: 0
      t.decimal :tax_rate, precision: 5, scale: 2, null: false, default: 0
      t.boolean :active, null: false, default: true
      t.boolean :track_inventory, null: false, default: true

      t.timestamps
    end

    add_index :products, :sku, unique: true
    add_index :products, :barcode, unique: true,
              where: "barcode IS NOT NULL AND barcode <> ''"
  end
end