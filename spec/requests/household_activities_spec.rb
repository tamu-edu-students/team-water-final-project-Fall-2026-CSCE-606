require "rails_helper"

RSpec.describe "Household activity history", type: :request do
  let!(:user) do
    User.create!(
      name: "Activity Admin",
      email: "activity-admin@example.com",
      password: "password123"
    )
  end

  let!(:member) do
    User.create!(
      name: "Activity Member",
      email: "activity-member@example.com",
      password: "password123"
    )
  end

  let!(:outsider) do
    User.create!(
      name: "Outside User",
      email: "activity-outsider@example.com",
      password: "password123"
    )
  end

  let!(:household) do
    Household.create!(name: "Activity House", creator: user)
  end

  before do
    household.household_memberships.create!(user: user, role: "admin")
    household.household_memberships.create!(user: member, role: "member")
  end

  def login_as(account)
    post login_path, params: {
      email: account.email,
      password: "password123"
    }
  end

  def log_activity(category: "chores", title: "Clean Kitchen", actor: user)
    HouseholdActivityLogger.log(
      household: household,
      actor: actor,
      category: category,
      action: "created",
      subject_name: title,
      description: "Created #{title}"
    )
  end

  def result
    JSON.parse(response.body)
  end

  def activity_path
    household_household_activities_path(household)
  end

  it "requires authentication" do
    get activity_path

    expect(response).to redirect_to(login_path)
  end

  it "allows administrators to view activity history" do
    log_activity
    login_as(user)

    get activity_path

    expect(response).to have_http_status(:ok)
    expect(result["activities"].size).to eq(1)
    expect(result["activities"].first["actor_name"]).to eq(user.name)
  end

  it "allows regular members to view activity history" do
    log_activity
    login_as(member)

    get activity_path

    expect(response).to have_http_status(:ok)
    expect(result["total"]).to eq(1)
  end

  it "prevents non-members from accessing activity history" do
    login_as(outsider)

    get activity_path

    expect(response).to have_http_status(:not_found)
  end

  it "filters activities by category" do
    log_activity
    log_activity(category: "expenses", title: "Electricity Bill")
    login_as(user)

    get activity_path, params: { category: "expenses" }

    expect(result["total"]).to eq(1)
    expect(result["activities"].first["category"]).to eq("expenses")
  end

  it "searches activities without case sensitivity" do
    log_activity(title: "Clean Kitchen")
    log_activity(title: "Wash Dishes")
    login_as(user)

    get activity_path, params: { search: "KITCHEN" }

    expect(result["total"]).to eq(1)
    expect(result["activities"].first["subject_name"]).to eq("Clean Kitchen")
  end

  it "searches by actor name" do
    log_activity
    log_activity(title: "Wash Dishes", actor: member)
    login_as(user)

    get activity_path, params: { search: member.name }

    expect(result["total"]).to eq(1)
    expect(result["activities"].first["actor_name"]).to eq(member.name)
  end

  it "returns newest activities first" do
    older = log_activity(title: "Older Chore")
    older.update!(created_at: 1.day.ago)
    log_activity(title: "Newer Chore")
    login_as(user)

    get activity_path

    expect(result["activities"].map { |a| a["subject_name"] }).to eq(
      [ "Newer Chore", "Older Chore" ]
    )
  end

  it "returns an empty result when nothing matches" do
    log_activity
    login_as(user)

    get activity_path, params: { search: "nonexistent" }

    expect(result["activities"]).to be_empty
    expect(result["total"]).to eq(0)
    expect(result["has_more"]).to be(false)
  end

  it "rejects unsupported categories" do
    login_as(user)

    get activity_path, params: { category: "invalid" }

    expect(response).to have_http_status(:bad_request)
  end

  it "paginates activity history" do
    26.times do |index|
      log_activity(title: "Chore #{index}")
    end

    login_as(user)

    get activity_path, params: { page: 1 }

    expect(result["activities"].size).to eq(25)
    expect(result["has_more"]).to be(true)
    expect(result["total"]).to eq(26)

    get activity_path, params: { page: 2 }

    expect(result["activities"].size).to eq(1)
    expect(result["has_more"]).to be(false)
  end

  it "does not expose activity from another household" do
    other_household = Household.create!(
      name: "Other Household",
      creator: outsider
    )

    HouseholdActivityLogger.log(
      household: other_household,
      actor: outsider,
      category: "chores",
      action: "created",
      subject_name: "Private Chore",
      description: "Created Private Chore"
    )

    log_activity
    login_as(user)

    get activity_path

    expect(result["total"]).to eq(1)
    expect(response.body).not_to include("Private Chore")
  end

  it "displays the activity history button and modal in House Hub" do
    login_as(user)

    get household_rules_path(household)

    expect(response).to have_http_status(:ok)

    document = Nokogiri::HTML(response.body)

    expect(document.at_css("#activity-history-dialog")).to be_present
    expect(response.body).to include("Activity History")
  end
end
