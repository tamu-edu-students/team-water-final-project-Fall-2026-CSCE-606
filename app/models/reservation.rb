class Reservation < ApplicationRecord
  belongs_to :shared_resource
  belongs_to :user
  delegate :household, to: :shared_resource

  validates :starts_at, :ends_at, presence: true
  validates :purpose, length: { maximum: 200 }
  validate :positive_duration
  validate :booker_is_a_member, if: -> { new_record? || will_save_change_to_shared_resource_id? || will_save_change_to_user_id? }
  validate :slot_is_available

  scope :overlapping, ->(from, to) { where("starts_at < ? AND ends_at > ?", to, from) }

  def manageable_by?(member)
    member.present? && household.users.exists?(id: member.id) &&
      (user_id == member.id || household.admin?(member))
  end

  def save_booking
    # Roll back the failed statement before rendering or querying after a race.
    self.class.transaction(requires_new: true) do
      # Serialize application bookings for one resource before checking availability.
      # The exclusion constraint remains the final guard for writes outside this path.
      shared_resource.lock! if shared_resource&.persisted?
      save
    end
  rescue ActiveRecord::Deadlocked
    errors.add(:base, "Another booking changed at the same time. Please try again.")
    false
  rescue ActiveRecord::StatementInvalid => error
    raise unless error.cause.is_a?(PG::ExclusionViolation)

    errors.add(:base, "This resource was just booked for that time. Please choose another slot.")
    false
  end

  private

  def positive_duration
    return unless starts_at && ends_at

    errors.add(:ends_at, "must be after the start time") unless ends_at > starts_at
  end

  def booker_is_a_member
    return unless shared_resource && user

    errors.add(:user, "must belong to this household") unless household.users.exists?(id: user_id)
  end

  def slot_is_available
    return unless shared_resource && starts_at && ends_at && ends_at > starts_at

    conflict = shared_resource.reservations.overlapping(starts_at, ends_at)
                              .where.not(id: id).includes(:user).order(:starts_at).first
    return unless conflict

    errors.add(:base, "#{shared_resource.name} is already booked by #{conflict.user.name} " \
                     "from #{conflict.starts_at.strftime('%b %-d, %Y %H:%M %Z')} " \
                     "to #{conflict.ends_at.strftime('%b %-d, %Y %H:%M %Z')}. Choose another slot.")
  end
end
