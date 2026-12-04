When("I rename the notification household to {string}") do |name|
  patch vault_household_rules_path(@notification_household),
        household: { name: name }
end

Then("the notification household name should be {string}") do |name|
  expect(@notification_household.reload.name).to eq(name)
end
