class Product < ApplicationRecord
  belongs_to :category
  belongs_to :unit

  normalizes :barcode, with: ->(value) { value.strip.presence }
  normalizes :sku, with: ->(value) { value.strip.upcase }

  validates :sku, presence: true, uniqueness: { case_sensitive: false }
  validates :name, presence: true
  validates :barcode, uniqueness: true, allow_nil: true
  validates :selling_price, numericality: { greater_than_or_equal_to: 0 }
  validates :tax_rate, numericality: { greater_than_or_equal_to: 0, less_than_or_equal_to: 100 }

  scope :active, -> { where(active: true) }
end
