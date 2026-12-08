class Unit < ApplicationRecord
  has_many :products, dependent: :restrict_with_error

  validates :name, presence: true
  validates :symbol, presence: true, uniqueness: { case_sensitive: false }
end
