class SharedResource < ApplicationRecord
  belongs_to :household
  has_many :reservations, dependent: :destroy

  normalizes :name, with: ->(name) { name.strip }
  validates :name, presence: true, length: { maximum: 100 },
                   uniqueness: { scope: :household_id, case_sensitive: false }
  validates :description, length: { maximum: 1000 }
end
