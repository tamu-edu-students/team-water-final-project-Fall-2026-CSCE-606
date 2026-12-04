require "rails_helper"

RSpec.describe "Household activity integrity", type: :request do
  let!(:admin) do
    User.create!(
      name: "Audit Admin",
      email: "audit-admin@example.com",
      password: "password123"
    )
  end

  let!(:member) do
    User.create!(
      name: "Audit Member",
      email: "audit-member@example.com",
      password: "password123"
    )
  end

  let!(:household) do
    Household.create!(name: "Audit House", creator: admin)
  end

  before do
    household.household_memberships.create!(user: admin, role: "admin")
    household.household_memberships.create!(user: member, role: "member")
  end

  def login_as(user)
    post login_path, params: {
      email: user.email,
      password: "password123"
    }
  end

  def create_chore
    chore = household.chores.create!(
      title: "Audit Kitchen Cleaning",
      description: "Clean kitchen",
      creator: admin,
      category: "Kitchen",
      frequency: "NONE",
      due_at: 1.day.from_now
    )

    chore.chore_assignments.create!(user: member)
    chore
  end

  it "does not log failed chore creation" do
    login_as(admin)

    expect {
      post household_chores_path(household), params: {
        chore: {
          title: "",
          assignee_ids: [ member.id.to_s ]
        }
      }
    }.not_to change(HouseholdActivity, :count)
  end

  it "does not log unauthorized chore deletion" do
    chore = create_chore
    login_as(member)

    expect {
      delete household_chore_path(household, chore)
    }.not_to change(HouseholdActivity, :count)

    expect(Chore.exists?(chore.id)).to be(true)
  end

  it "does not duplicate chore completion activities" do
    chore = create_chore
    login_as(member)

    expect {
      patch complete_household_chore_path(household, chore)
    }.to change(HouseholdActivity, :count).by(1)

    expect {
      patch complete_household_chore_path(household, chore)
    }.not_to change(HouseholdActivity, :count)

    expect(chore.chore_completions.count).to eq(1)
  end

  it "does not log unauthorized invitation code regeneration" do
    login_as(member)
    original_code = household.invite_code

    expect {
      patch regenerate_invite_code_household_path(household)
    }.not_to change(HouseholdActivity, :count)

    expect(household.reload.invite_code).to eq(original_code)
  end

  it "records invitation regeneration without exposing the code" do
    login_as(admin)
    original_code = household.invite_code

    expect {
      patch regenerate_invite_code_household_path(household)
    }.to change(HouseholdActivity, :count).by(1)

    activity = household.household_activities.last

    expect(activity.action).to eq("regenerated")
    expect(activity.description).not_to include(original_code)
    expect(activity.description).not_to include(household.reload.invite_code)
  end

  it "does not duplicate payment activity records" do
    expense = household.expenses.create!(
      title: "Electricity Bill",
      amount: 50,
      expense_date: Date.current,
      due_date: Date.current + 7,
      created_by: admin
    )

    participant = expense.expense_participants.create!(
      user: member,
      amount_owed: 50,
      payment_status: "pending"
    )

    login_as(member)

    expect {
      patch mark_paid_household_expense_path(household, expense),
            params: { participant_id: participant.id }
    }.to change(HouseholdActivity, :count).by(1)

    expect {
      patch mark_paid_household_expense_path(household, expense),
            params: { participant_id: participant.id }
    }.not_to change(HouseholdActivity, :count)

    expect(participant.reload.payment_status).to eq("paid")
  end

  it "removes associated activity records when a household is destroyed" do
    activity = HouseholdActivityLogger.log(
      household: household,
      actor: admin,
      category: "membership",
      action: "created",
      subject_name: household.name,
      description: "Created household"
    )

    household.destroy!

    expect(HouseholdActivity.exists?(activity.id)).to be(false)
    expect(User.exists?(admin.id)).to be(true)
    expect(User.exists?(member.id)).to be(true)
  end
end
