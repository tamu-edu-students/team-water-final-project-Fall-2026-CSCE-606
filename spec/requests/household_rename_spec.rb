require "rails_helper"

RSpec.describe "Household rename", type: :request do
  let!(:admin) do
    User.create!(
      name: "Rename Admin",
      email: "rename-admin@example.com",
      password: "password123"
    )
  end

  let!(:member) do
    User.create!(
      name: "Rename Member",
      email: "rename-member@example.com",
      password: "password123"
    )
  end

  let!(:household) do
    Household.create!(
      name: "Original Household",
      creator: admin
    )
  end

  before do
    household.household_memberships.create!(
      user: admin,
      role: "admin"
    )

    household.household_memberships.create!(
      user: member,
      role: "member"
    )
  end

  def login_as(user)
    post login_path, params: {
      email: user.email,
      password: "password123"
    }
  end

  def rename_household(name)
    patch vault_household_rules_path(household),
          params: { household: { name: name } }
  end

  it "allows an administrator to rename the household" do
    login_as(admin)

    rename_household("New Household")

    expect(response).to redirect_to(household_rules_path(household))
    expect(household.reload.name).to eq("New Household")
  end

  it "prevents regular members from renaming the household" do
    login_as(member)

    expect {
      rename_household("Unauthorized Name")
    }.not_to change(HouseholdActivity, :count)

    expect(household.reload.name).to eq("Original Household")
  end

  it "requires authentication" do
    rename_household("Unauthorized Name")

    expect(response).to redirect_to(login_path)
    expect(household.reload.name).to eq("Original Household")
  end

  it "rejects an empty household name" do
    login_as(admin)

    expect {
      rename_household("")
    }.not_to change(HouseholdActivity, :count)

    expect(household.reload.name).to eq("Original Household")
  end

  it "rejects a whitespace-only household name" do
    login_as(admin)

    rename_household("   ")

    expect(household.reload.name).to eq("Original Household")
  end

  it "preserves the invitation code and memberships" do
    login_as(admin)

    original_code = household.invite_code
    original_members = household.user_ids.sort

    rename_household("New Household")

    household.reload

    expect(household.invite_code).to eq(original_code)
    expect(household.user_ids.sort).to eq(original_members)
  end

  it "records the original and updated names in activity history" do
    login_as(admin)

    expect {
      rename_household("New Household")
    }.to change(HouseholdActivity, :count).by(1)

    activity = household.household_activities.last

    expect(activity.category).to eq("household")
    expect(activity.actor_name).to eq(admin.name)
    expect(activity.description).to eq(
      "Renamed household from Original Household to New Household"
    )
  end

  it "does not log an unchanged household name" do
    login_as(admin)

    expect {
      rename_household("Original Household")
    }.not_to change(HouseholdActivity, :count)
  end

  it "displays the updated household name in House Hub" do
    login_as(admin)

    rename_household("New Household")

    get household_rules_path(household)

    expect(response.body).to include("New Household House Hub")
  end

  it "displays the household name field for administrators" do
    login_as(admin)

    get household_rules_path(household)

    document = Nokogiri::HTML(response.body)
    field = document.at_css(
      '#vault-edit-dialog input[name="household[name]"]'
    )

    expect(field).to be_present
    expect(field["value"]).to eq("Original Household")
  end
end
