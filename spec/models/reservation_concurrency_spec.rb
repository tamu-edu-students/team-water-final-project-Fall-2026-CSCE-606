require "rails_helper"

RSpec.describe "Concurrent resource bookings", type: :model do
  self.use_transactional_tests = false

  it "allows only one competing request to reserve a slot and returns a normal conflict for the other" do
    user = User.create!(name: "Concurrent booker", email: "concurrent-#{SecureRandom.hex(6)}@example.com", password: "password123")
    household = Household.create!(name: "Concurrency test", creator: user)
    household.household_memberships.create!(user:)
    resource = household.shared_resources.create!(name: "Projector")
    ready = Queue.new
    start = Queue.new
    threads = 2.times.map do
      Thread.new do
        ActiveRecord::Base.connection_pool.with_connection do
          candidate = Reservation.new(shared_resource_id: resource.id, user_id: user.id,
                                      starts_at: "2027-02-10T10:00", ends_at: "2027-02-10T11:00")
          ready << true
          start.pop
          candidate.save_booking ? :booked : :conflict
        end
      end
    end
    2.times { ready.pop }
    2.times { start << true }
    expect(threads.map(&:value)).to contain_exactly(:booked, :conflict)
    expect(resource.reservations.count).to eq(1)
  ensure
    threads&.each { |thread| thread.join rescue nil }
    household&.destroy!
    user&.destroy!
  end
end
