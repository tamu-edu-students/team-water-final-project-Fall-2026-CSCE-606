require "rails_helper"

RSpec.describe HouseholdActivityLogger do
  let!(:user) do
    User.create!(
      name: "Activity User",
      email: "activity-user@example.com",
      password: "password123"
    )
  end

  let!(:household) do
    Household.create!(
      name: "Activity Household",
      creator: user
    )
  end

  let(:attributes) do
    {
      household: household,
      actor: user,
      category: "chores",
      action: "created",
      subject_name: "Clean Kitchen",
      description: "Created chore: Clean Kitchen"
    }
  end

  it "creates a household activity record" do
    expect {
      described_class.log(**attributes)
    }.to change(HouseholdActivity, :count).by(1)
  end

  it "records the responsible user and household" do
    activity = described_class.log(**attributes)

    expect(activity.household).to eq(household)
    expect(activity.user).to eq(user)
    expect(activity.actor_name).to eq(user.name)
  end

  it "records the activity category and description" do
    activity = described_class.log(**attributes)

    expect(activity.category).to eq("chores")
    expect(activity.action).to eq("created")
    expect(activity.subject_name).to eq("Clean Kitchen")
    expect(activity.description).to eq("Created chore: Clean Kitchen")
  end

  it "preserves the original actor name" do
    activity = described_class.log(**attributes)

    user.update!(name: "Updated Name")

    expect(activity.reload.actor_name).to eq("Activity User")
  end

  it "supports system-generated activities" do
    activity = described_class.log(
      **attributes.merge(actor: nil)
    )

    expect(activity.user).to be_nil
    expect(activity.actor_name).to eq("System")
  end

  it "rejects unsupported activity categories" do
    expect {
      described_class.log(
        **attributes.merge(category: "invalid")
      )
    }.to raise_error(ActiveRecord::RecordInvalid)
  end

  it "rejects unsupported actions" do
    expect {
      described_class.log(
        **attributes.merge(action: "invalid")
      )
    }.to raise_error(ActiveRecord::RecordInvalid)
  end
end
