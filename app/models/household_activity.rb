class HouseholdActivity < ApplicationRecord
  CATEGORIES = %w[
    chores
    expenses
    rules
    membership
    household
    inventory
  ].freeze

  ACTIONS = %w[
    created
    updated
    deleted
    completed
    paid
    proposed
    voted
    amended
    joined
    left
    removed
    promoted
    regenerated
    purchased
  ].freeze

  belongs_to :household
  belongs_to :user, optional: true

  validates :actor_name, presence: true
  validates :category, inclusion: { in: CATEGORIES }
  validates :action, inclusion: { in: ACTIONS }
  validates :subject_name, presence: true
  validates :description, presence: true

  scope :recent_first, -> {
    order(created_at: :desc, id: :desc)
  }

  scope :by_category, ->(category) {
    where(category: category)
  }
end
