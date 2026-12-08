class CreateUnits < ActiveRecord::Migration[8.1]
  def change
  create_table :units do |t|
    t.string :name, null: false
    t.string :symbol, null: false

    t.timestamps
  end

  add_index :units, :symbol, unique: true
end
end
