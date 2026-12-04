class HouseholdActivityQuery
  PER_PAGE = 25

  CATEGORIES = %w[
    chores
    expenses
    inventory
    rules
    membership
    household
  ].freeze

  def initialize(household:, category: nil, search: nil, page: 1)
    @household = household
    @category = category.to_s
    @search = search.to_s.strip.downcase
    @page = [ page.to_i, 1 ].max
  end

  def call
    records = household_records + inventory_records

    if @category.present?
      records.select! { |record| record[:category] == @category }
    end

    if @search.present?
      records.select! do |record|
        [
          record[:actor_name],
          record[:description],
          record[:subject_name],
          record[:category],
          record[:action]
        ].join(" ").downcase.include?(@search)
      end
    end

    records.sort_by! do |record|
      [ record[:timestamp], record[:id] ]
    end

    records.reverse!

    offset = (@page - 1) * PER_PAGE
    page_records = records.slice(offset, PER_PAGE) || []

    {
      activities: page_records,
      page: @page,
      has_more: offset + PER_PAGE < records.size,
      total: records.size
    }
  end

  private

  def household_records
    @household.household_activities.map do |activity|
      {
        id: "household-#{activity.id}",
        actor_name: activity.actor_name,
        category: activity.category,
        action: activity.action,
        subject_name: activity.subject_name,
        description: activity.description,
        timestamp: activity.created_at
      }
    end
  end

  def inventory_records
    @household.inventory_activities.includes(:user).map do |activity|
      {
        id: "inventory-#{activity.id}",
        actor_name: activity.actor_name,
        category: "inventory",
        action: activity.action,
        subject_name: activity.item_name,
        description: inventory_description(activity),
        timestamp: activity.updated_at
      }
    end
  end

  def inventory_description(activity)
    description = "#{activity.action.capitalize} inventory item: #{activity.item_name}"
    changes = activity.change_lines

    changes.any? ? "#{description} (#{changes.join(', ')})" : description
  end
end
