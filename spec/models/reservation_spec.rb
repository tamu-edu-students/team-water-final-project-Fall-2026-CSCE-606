require "rails_helper"

RSpec.describe Reservation, type: :model do
  let!(:member) { User.create!(name: "Booker", email: "booking@example.com", password: "password123") }
  let!(:household) { Household.create!(name: "Booking house", creator: member) }
  let!(:resource) { household.shared_resources.create!(name: "Study room") }
  let(:start_time) { Time.zone.parse("2027-02-10 10:00") }

  before { household.household_memberships.create!(user: member) }

  def booking(from: start_time, to: start_time + 1.hour, item: resource)
    described_class.new(shared_resource: item, user: member, starts_at: from, ends_at: to)
  end

  it "accepts a free slot and rejects overlaps with useful conflict details" do
    booking.save!
    conflict = booking(from: start_time + 30.minutes)
    expect(conflict).not_to be_valid
    expect(conflict.errors.full_messages.join).to include("Study room", "Booker", "10:00", "11:00")
  end

  it "rejects identical, contained, and enveloping intervals" do
    booking.save!
    [ [ 0, 60 ], [ 15, 45 ], [ -30, 90 ], [ -30, 30 ] ].each do |from, to|
      expect(booking(from: start_time + from.minutes, to: start_time + to.minutes)).not_to be_valid
    end
  end

  it "allows adjacent slots on either side and the same times for another resource" do
    booking.save!
    expect(booking(from: start_time - 1.hour, to: start_time)).to be_valid
    expect(booking(from: start_time + 1.hour, to: start_time + 2.hours)).to be_valid
    other = household.shared_resources.create!(name: "Washing machine")
    expect(booking(item: other)).to be_valid
  end

  it "rejects missing, equal, and reversed timestamps" do
    expect(booking(from: nil)).not_to be_valid
    expect(booking(to: nil)).not_to be_valid
    expect(booking(to: start_time)).not_to be_valid
    expect(booking(to: start_time - 1.minute)).not_to be_valid
  end

  it "allows editing a booking without conflicting with itself" do
    existing = booking.tap(&:save!)
    existing.purpose = "Exam prep"
    expect(existing.save_booking).to be(true)
  end

  it "keeps the original slot when an edit overlaps another booking" do
    existing = booking.tap(&:save!)
    booking(from: start_time + 1.hour, to: start_time + 2.hours).save!
    existing.ends_at = start_time + 90.minutes
    expect(existing.save_booking).to be(false)
    expect(existing.reload.ends_at).to eq(start_time + 1.hour)
  end

  it "requires the booker to belong to the resource household" do
    outsider = User.create!(name: "Outsider", email: "booking-outsider@example.com", password: "password123")
    expect(booking.tap { |item| item.user = outsider }).not_to be_valid
  end

  it "enforces overlap protection even if Rails validation is bypassed" do
    booking.save!
    expect do
      described_class.transaction(requires_new: true) { booking.save!(validate: false) }
    end.to raise_error(ActiveRecord::StatementInvalid) { |error| expect(error.cause).to be_a(PG::ExclusionViolation) }
    expect(resource.reservations.count).to eq(1)
  end

  it "converts a database conflict after a stale availability check into a form error" do
    booking.save!
    stale = booking
    # Simulates validation having observed a free slot before a competing write.
    allow(stale).to receive(:slot_is_available)
    expect(stale.save_booking).to be(false)
    expect(stale.errors[:base]).to include(/just booked/)
    expect(resource.reservations.count).to eq(1)
  end

  it "enforces positive duration in the database" do
    expect do
      described_class.transaction(requires_new: true) { booking(to: start_time).save!(validate: false) }
    end.to raise_error(ActiveRecord::StatementInvalid) { |error| expect(error.cause).to be_a(PG::CheckViolation) }
  end

  it "releases the slot when a booking is cancelled" do
    booking.tap(&:save!).destroy!
    expect(booking.save_booking).to be(true)
  end
end

RSpec.describe SharedResource, type: :model do
  it "normalizes names and enforces household-scoped uniqueness" do
    user = User.create!(name: "Admin", email: "resource-admin@example.com", password: "password123")
    household = Household.create!(name: "One", creator: user)
    resource = household.shared_resources.create!(name: "  Study room  ")
    expect(resource.name).to eq("Study room")
    expect(household.shared_resources.new(name: "study ROOM")).not_to be_valid
    other = Household.create!(name: "Two", creator: user)
    expect(other.shared_resources.new(name: "Study room")).to be_valid
    expect(household.shared_resources.new(name: "  ")).not_to be_valid
  end
end
