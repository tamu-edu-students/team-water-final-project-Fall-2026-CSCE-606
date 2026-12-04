Given("a reservation household with a shared study room") do
  @reservation_member = User.create!(name: "Reservation member", email: "reservation-member@example.com", password: "password123")
  @reservation_roommate = User.create!(name: "Reservation roommate", email: "reservation-roommate@example.com", password: "password123")
  @reservation_household = Household.create!(name: "Reservation home", creator: @reservation_roommate)
  @reservation_household.household_memberships.create!(user: @reservation_member)
  @reservation_household.household_memberships.create!(user: @reservation_roommate, role: "admin")
  @study_room = @reservation_household.shared_resources.create!(name: "Shared study room")
  @reservation_date = Date.tomorrow.iso8601
end

Given("I am signed in as the reservation member") do
  visit login_path
  fill_in "Email", with: @reservation_member.email
  fill_in "Password", with: "password123"
  click_button "Log In"
end

When("I book the study room from {string} to {string}") do |from, to|
  visit household_reservations_path(@reservation_household)
  select "Shared study room", from: "Shared resource"
  fill_in "Starts at", with: "#{@reservation_date}T#{from}"
  fill_in "Ends at", with: "#{@reservation_date}T#{to}"
  fill_in "What is it for? (optional)", with: "Study session"
  click_button "Book resource"
end

Given("my roommate booked the study room from {string} to {string}") do |from, to|
  @roommate_booking = @study_room.reservations.create!(user: @reservation_roommate,
    starts_at: "#{@reservation_date}T#{from}", ends_at: "#{@reservation_date}T#{to}")
end

Then("I should see the reservation confirmation") do
  expect(page).to have_content("Reservation booked.")
  expect(page).to have_content("Study session")
end

Then("I should see who already booked the slot") do
  expect(page).to have_content("already booked by Reservation roommate")
end

Then("the study room has {int} reservation(s)") do |count|
  expect(@study_room.reservations.count).to eq(count)
end

Then("my study room booking appears in the household calendar") do
  visit calendar_path(month: Date.tomorrow.strftime("%Y-%m"), household_id: @reservation_household.id, view: "household")
  within(".dashboard-calendar-item--reservation") { expect(page).to have_content("Shared study room") }
end

When("I cancel my study room reservation") do
  click_button "Cancel booking"
end

Then("my cancelled reservation is absent from the calendar") do
  visit calendar_path(month: Date.tomorrow.strftime("%Y-%m"), household_id: @reservation_household.id, view: "household")
  expect(page).not_to have_css(".dashboard-calendar-item--reservation")
end

When("I try to cancel my roommate's study room reservation") do
  page.driver.submit :delete, household_reservation_path(@reservation_household, @roommate_booking), {}
end

Then("the reservation action is forbidden") do
  expect(page.status_code).to eq(403)
end

Given("a private reservation household I do not belong to") do
  @private_reservation_household = Household.create!(name: "Private home", creator: @reservation_roommate)
end

When("I open the private household reservations") do
  visit household_reservations_path(@private_reservation_household)
end

Then("the private reservation page is not found") do
  expect(page.status_code).to eq(404)
end
