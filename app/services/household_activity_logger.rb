class HouseholdActivityLogger
  def self.log(household:, actor:, category:, action:,
               subject_name:, description:)
    household.household_activities.create!(
      user: actor,
      actor_name: actor&.name || "System",
      category: category,
      action: action,
      subject_name: subject_name,
      description: description
    )
  end
end
