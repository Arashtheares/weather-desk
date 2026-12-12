class User < ApplicationRecord
  has_secure_password
  normalizes :email, with: ->(value) { value.strip.downcase }
  validates :email, presence: true, uniqueness: true
  validates :role, inclusion: { in: %w[member admin] }
  has_many :locations
  has_many :audit_events

  def admin?
    role == "admin"
  end
end
