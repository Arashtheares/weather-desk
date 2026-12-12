class Location < ApplicationRecord
  belongs_to :user
  normalizes :query, with: ->(value) { value.squish.downcase }
  validates :name, presence: true, length: { maximum: 80 }
  validates :query, format: { with: /\A[\p{L}\p{N} ,.'’()\-]+\z/u }, length: { in: 2..100 }
end
