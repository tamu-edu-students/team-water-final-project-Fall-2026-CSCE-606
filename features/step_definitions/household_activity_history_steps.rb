When("I open House Hub for activity history") do
  get household_rules_path(@notification_household)

  expect(last_response.status).to eq(200)
end

Then("the activity history modal should be available") do
  document = Nokogiri::HTML(last_response.body)

  expect(
    document.at_css("#activity-history-dialog")
  ).not_to be_nil

  expect(last_response.body).to include("Activity History")
end

When("I request the household activity history") do
  get household_household_activities_path(@notification_household)

  expect(last_response.status).to eq(200)
end

Then("the activity history should contain {string}") do |title|
  result = JSON.parse(last_response.body)

  expect(
    result["activities"].map { |activity| activity["subject_name"] }
  ).to include(title)
end

When("I filter household activity history by {string}") do |category|
  get household_household_activities_path(@notification_household),
      category: category

  expect(last_response.status).to eq(200)
end

Then("all returned household activities should belong to {string}") do |category|
  result = JSON.parse(last_response.body)

  expect(result["activities"]).not_to be_empty

  expect(
    result["activities"].map { |activity| activity["category"] }.uniq
  ).to eq([ category ])
end
