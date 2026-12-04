require "rails_helper"

RSpec.describe HouseholdActivityQuery do
  let!(:user) do
    User.create!(
      name: "History User",
      email: "history-query@example.com",
      password: "password123"
    )
  end

  let!(:household) do
    Household.create!(name: "History House", creator: user)
  end

  let!(:item) do
    household.inventory_items.create!(
      name: "Milk",
      room: InventoryItem::ROOMS.keys.first,
      quantity: 2
    )
  end

  before do
    InventoryActivity.log_snapshot(item, user, "added")

    HouseholdActivityLogger.log(
      household: household,
      actor: user,
      category: "chores",
      action: "created",
      subject_name: "Clean Kitchen",
      description: "Created chore: Clean Kitchen"
    )
  end

  it "combines household and inventory activities" do
    result = described_class.new(household: household).call

    expect(result[:total]).to eq(2)

    expect(
      result[:activities].pluck(:category)
    ).to contain_exactly("chores", "inventory")
  end

  it "filters existing inventory history" do
    result = described_class.new(
      household: household,
      category: "inventory"
    ).call

    expect(result[:total]).to eq(1)
    expect(result[:activities].first[:subject_name]).to eq("Milk")
  end

  it "searches existing inventory records" do
    result = described_class.new(
      household: household,
      search: "milk"
    ).call

    expect(result[:total]).to eq(1)
    expect(result[:activities].first[:category]).to eq("inventory")
  end

  it "includes inventory change details" do
    result = described_class.new(
      household: household,
      category: "inventory"
    ).call

    expect(
      result[:activities].first[:description]
    ).to include("Milk", "Count 2")
  end

  it "preserves existing inventory history after item removal" do
    item.destroy!

    result = described_class.new(
      household: household,
      category: "inventory"
    ).call

    expect(result[:total]).to eq(1)
    expect(result[:activities].first[:subject_name]).to eq("Milk")
  end
end
