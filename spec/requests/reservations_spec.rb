require "rails_helper"

RSpec.describe "Resource reservations", type: :request do
  let!(:admin) { User.create!(name: "Admin", email: "res-admin@example.com", password: "password123") }
  let!(:member) { User.create!(name: "Member", email: "res-member@example.com", password: "password123") }
  let!(:roommate) { User.create!(name: "Roommate", email: "res-roommate@example.com", password: "password123") }
  let!(:household) { Household.create!(name: "Our home", creator: admin) }
  let!(:resource) { household.shared_resources.create!(name: "Study room") }
  let(:slot) { { shared_resource_id: resource.id, starts_at: "2027-02-10T10:00", ends_at: "2027-02-10T11:00", purpose: "Study group" } }

  before do
    household.household_memberships.create!(user: admin, role: "admin")
    household.household_memberships.create!(user: member)
    household.household_memberships.create!(user: roommate)
  end

  def sign_in(user)
    post login_path, params: { email: user.email, password: "password123" }
  end

  def reserve(user = member)
    Reservation.create!(slot.except(:shared_resource_id).merge(shared_resource: resource, user:))
  end

  it "requires authentication" do
    get household_reservations_path(household)
    expect(response).to redirect_to(login_path)
    post household_reservations_path(household), params: { reservation: slot }
    expect(response).to redirect_to(login_path)
    expect(household.reservations.count).to eq(0)
  end

  it "books as the signed-in member and ignores forged ownership" do
    sign_in(member)
    expect do
      post household_reservations_path(household), params: { reservation: slot.merge(user_id: admin.id, household_id: 999) }
    end.to change(Reservation, :count).by(1)
    expect(Reservation.last.user).to eq(member)
    follow_redirect!
    expect(Nokogiri::HTML(response.body).text).to include("Reservation booked.", "Study group", "Member (you)")
  end

  it "shows conflict feedback and preserves entered form values" do
    reserve(roommate)
    sign_in(member)
    post household_reservations_path(household), params: { reservation: slot }
    expect(response).to have_http_status(:unprocessable_entity)
    expect(response.body).to include("already booked by Roommate", "Study group")
    expect(household.reservations.count).to eq(1)
  end

  it "rejects malformed dates and a missing resource without creating a booking" do
    sign_in(member)
    post household_reservations_path(household), params: { reservation: slot.merge(starts_at: "not a date", shared_resource_id: "") }
    expect(response).to have_http_status(:unprocessable_entity)
    expect(household.reservations.count).to eq(0)
  end

  it "blocks cross-household reads, resource selection, edits, and cancellations" do
    other = Household.create!(name: "Private", creator: admin)
    other.household_memberships.create!(user: admin, role: "admin")
    private_resource = other.shared_resources.create!(name: "Secret room")
    private_booking = private_resource.reservations.create!(user: admin, starts_at: slot[:starts_at], ends_at: slot[:ends_at])
    sign_in(member)
    get household_reservations_path(other)
    expect(response).to have_http_status(:not_found)
    post household_reservations_path(household), params: { reservation: slot.merge(shared_resource_id: private_resource.id) }
    expect(response).to have_http_status(:not_found)
    patch household_reservation_path(household, private_booking), params: { reservation: slot }
    expect(response).to have_http_status(:not_found)
    delete household_reservation_path(household, private_booking)
    expect(response).to have_http_status(:not_found)
    expect(private_booking.reload.shared_resource).to eq(private_resource)
  end

  it "lets members view all bookings but not change another member's booking" do
    existing = reserve(roommate)
    sign_in(member)
    get household_reservations_path(household)
    expect(response.body).to include("Roommate", "Study group")
    get edit_household_reservation_path(household, existing)
    expect(response).to have_http_status(:forbidden)
    patch household_reservation_path(household, existing), params: { reservation: slot.merge(purpose: "Stolen") }
    expect(response).to have_http_status(:forbidden)
    delete household_reservation_path(household, existing)
    expect(response).to have_http_status(:forbidden)
    expect(existing.reload.purpose).to eq("Study group")
  end

  it "lets the booker and an admin edit or cancel a reservation" do
    existing = reserve
    sign_in(member)
    patch household_reservation_path(household, existing), params: { reservation: slot.merge(purpose: "Exam prep") }
    expect(response).to have_http_status(:redirect)
    expect(existing.reload.purpose).to eq("Exam prep")
    sign_in(admin)
    patch household_reservation_path(household, existing), params: { reservation: slot.merge(purpose: "Updated by admin") }
    expect(existing.reload.user).to eq(member)
    expect(existing.purpose).to eq("Updated by admin")
    delete household_reservation_path(household, existing)
    expect(response).to have_http_status(:see_other)
    expect(Reservation.exists?(existing.id)).to be(false)
  end

  it "allows only admins to add resources and rejects duplicate names" do
    sign_in(member)
    post household_shared_resources_path(household), params: { shared_resource: { name: "Projector" } }
    expect(response).to have_http_status(:forbidden)
    sign_in(admin)
    post household_shared_resources_path(household), params: { shared_resource: { name: "Projector" } }
    expect(response).to have_http_status(:redirect)
    post household_shared_resources_path(household), params: { shared_resource: { name: "PROJECTOR" } }
    expect(response).to have_http_status(:unprocessable_entity)
    expect(household.shared_resources.count).to eq(2)
  end

  it "filters by resource and separates past bookings" do
    travel_to Time.zone.parse("2027-02-09 09:00") do
      reserve
      second = household.shared_resources.create!(name: "Washing machine")
      second.reservations.create!(user: member, starts_at: 2.days.ago, ends_at: 2.days.ago + 1.hour, purpose: "Old laundry")
      sign_in(member)
      get household_reservations_path(household, resource_id: second.id)
      expect(Nokogiri::HTML(response.body).css(".reservation-item")).to be_empty
      get household_reservations_path(household, resource_id: second.id, period: "past")
      expect(Nokogiri::HTML(response.body).css(".reservation-item").text).to include("Old laundry")
    end
  end

  it "prefills dates from the calendar and links from household navigation" do
    sign_in(member)
    get new_household_reservation_path(household, date: "2027-02-10")
    page = Nokogiri::HTML(response.body)
    expect(page.at_css("#reservation_starts_at")["value"]).to start_with("2027-02-10T09:00")
    expect(page.css("a").any? { |a| a["href"] == household_reservations_path(household) && a.text.include?("Reservations") }).to be(true)
  end

  it "includes reservations in the calendar API and household view, with personal view limited to the booker" do
    existing = reserve(roommate)
    sign_in(member)
    get "/households/#{household.id}/calendar", params: { from: "2027-02-10T00:00:00Z", to: "2027-02-11T00:00:00Z" }
    item = response.parsed_body.fetch("items").find { |i| i["type"] == "reservation" }
    expect(item).to include("id" => existing.id, "shared_resource_id" => resource.id, "booked_by" => "Roommate")
    get calendar_path, params: { month: "2027-02", household_id: household.id, view: "household" }
    expect(Nokogiri::HTML(response.body).css(".dashboard-calendar-item--reservation").text).to include("Study room")
    get calendar_path, params: { month: "2027-02", household_id: household.id, view: "personal" }
    expect(Nokogiri::HTML(response.body).css(".dashboard-calendar-item--reservation")).to be_empty
  end

  it "shows overnight reservations on each occupied day, excluding a midnight end date" do
    booking = resource.reservations.create!(user: member, starts_at: "2027-02-01T23:00", ends_at: "2027-02-03T00:00")
    sign_in(member)
    get calendar_path, params: { month: "2027-02", household_id: household.id }
    page = Nokogiri::HTML(response.body)
    expect(page.css(".dashboard-calendar-item--reservation").size).to eq(2)
    expect(page.css(".dashboard-calendar-item--reservation a").map { |a| a["href"] }.uniq).to eq([ household_reservation_path(household, booking) ])
  end

  it "clips overnight bookings to each occupied day in the new day and week views" do
    resource.reservations.create!(user: member, starts_at: "2027-02-01T23:00", ends_at: "2027-02-03T00:00")
    sign_in(member)
    get calendar_path, params: { date: "2027-02-02", period: "day", household_id: household.id }
    cards = Nokogiri::HTML(response.body).css(".dashboard-calendar-item--reservation")
    expect(cards.size).to eq(1)
    expect(cards.first["style"]).to include("top: 0px", "height: 1440px")
    get calendar_path, params: { date: "2027-02-02", period: "week", household_id: household.id }
    cards = Nokogiri::HTML(response.body).css(".dashboard-calendar-item--reservation")
    expect(cards.map { |card| card["style"] }).to contain_exactly(
      a_string_including("top: 1380px", "height: 60px"),
      a_string_including("top: 0px", "height: 1440px")
    )
  end

  it "paginates bookings and opens a calendar-linked booking even when it is outside the first page" do
    travel_to Time.zone.parse("2027-02-01 00:00") do
      26.times do |index|
        resource.reservations.create!(user: member, starts_at: Time.current + index.hours,
                                      ends_at: Time.current + (index + 1).hours, purpose: "Slot #{index}")
      end
      sign_in(member)
      get household_reservations_path(household, resource_id: resource.id)
      expect(Nokogiri::HTML(response.body).css(".reservation-item").size).to eq(25)
      get household_reservations_path(household, resource_id: resource.id, page: 2)
      expect(Nokogiri::HTML(response.body).css(".reservation-item").text).to include("Slot 25")
      get household_reservation_path(household, resource.reservations.order(:starts_at).last)
      expect(Nokogiri::HTML(response.body).css(".reservation-item").text).to include("Slot 25")
    end
  end

  %w[day week month].each do |period|
    it "applies reservation category filters to overnight bookings in #{period} view" do
      booking = resource.reservations.create!(user: roommate, starts_at: "2027-02-01T23:00", ends_at: "2027-02-03T00:00")
      sign_in(member)
      context = { date: "2027-02-02", period: period, household_id: household.id, view: "household" }
      get calendar_path, params: context.merge(categories: [ "reservation" ])
      expect(response).to have_http_status(:ok)
      cards = Nokogiri::HTML(response.body).css(".dashboard-calendar-item--reservation")
      expect(cards.size).to eq(period == "day" ? 1 : 2)
      expect(cards.css("a").map { |link| link["href"] }.uniq).to eq([ household_reservation_path(household, booking) ])

      get calendar_path, params: context.merge(categories: [ "bill" ])
      expect(response).to have_http_status(:ok)
      expect(Nokogiri::HTML(response.body).css(".dashboard-calendar-item--reservation")).to be_empty

      get calendar_path, params: context.merge(categories: [ "reservation" ], view: "personal")
      expect(Nokogiri::HTML(response.body).css(".dashboard-calendar-item--reservation")).to be_empty
    end
  end
end
