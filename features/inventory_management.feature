@inventory
Feature: Household inventory
  As a roommate
  I want to track the items in each room of our home
  So that we know what we have and what has run out

  Background:
    Given a household named "Pine Villa" exists
    And I am logged in as "alice@example.com"
    And I am a member of "Pine Villa"

  Scenario: Open the inventory from the top navigation
    When I open the dashboard for "Pine Villa"
    And I click the "Inventory" tab
    Then I should see "Choose a room to get started"
    And the "Inventory" tab should be highlighted

  Scenario: Choose a room to see its default items
    When I open the inventory for "Pine Villa"
    Then I should see "Choose a room to get started"
    When I choose the "kitchen" room
    Then the room should list "Cooking pots, Cups, Dish soap, Plates, Trash bags"

  Scenario: Add an item with a count
    When I add "Paper towels" with a count of 3 to the "kitchen" room
    Then I should see "Paper towels added to Kitchen."
    And "Paper towels" should have a count of 3

  Scenario: Add an item with an owner
    When I add "Blender" owned by "Alice" to the "kitchen" room
    Then I should see "Blender added to Kitchen."
    And "Blender" should show the owner "Alice"

  Scenario: Reject a duplicate item in the same room
    When I add "dish SOAP" with a count of 1 to the "kitchen" room
    Then I should see "Name already exists in this room"
    And "Dish soap" should have a count of 1

  Scenario: Edit an item
    When I edit "Plates" to be named "Dinner plates" with a count of 8
    Then I should see "Dinner plates updated."
    And "Dinner plates" should have a count of 8

  Scenario: Delete an item
    When I delete "Plates"
    Then I should see "Plates removed from Kitchen."
    And the room should not list "Plates"

  Scenario: An item that runs out shows on the dashboard
    When I lower the count of "Dish soap" by one
    Then "Dish soap" should have a count of 0
    When I open the dashboard for "Pine Villa"
    Then the inventory card should show "1 low on stock"
    And the inventory card should show "Dish soap"

  Scenario: An item at its low-stock threshold shows on the dashboard
    When I add "Paper towels" with a count of 3 and an alert at 2 to the "kitchen" room
    And I open the dashboard for "Pine Villa"
    Then the inventory card should show "All stocked"
    When I lower the count of "Paper towels" by one
    And I open the dashboard for "Pine Villa"
    Then the inventory card should show "1 low on stock"
    And the inventory card should show "Paper towels"

  Scenario: See who changed items in the history
    When I add "Paper towels" with a count of 3 to the "kitchen" room
    And I lower the count of "Paper towels" by one
    And I delete "Plates"
    And I open the inventory history
    Then the history should list "Alice | Removed | Plates | Kitchen | Count 6 · Owner Shared"
    And the history should list "Alice | Updated | Paper towels | Kitchen | Count 3 → 2"
    And the history should list "Alice | Added | Paper towels | Kitchen | Count 3 · Owner Shared"

  Scenario: Type a new count instead of clicking plus many times
    When I type a count of 50 for "Trash bags"
    Then I should see "Trash bags updated."
    And "Trash bags" should have a count of 50

  Scenario: Non-members cannot see the inventory
    Given I am logged in as "outsider@example.com"
    When I open the inventory for "Pine Villa"
    Then I should receive a not found response

  Scenario: Adding item without selecting a room or with invalid delta
    When I try to add an item without selecting a room
    Then I should see "Choose a room first."
    When I try to adjust an item with invalid delta
    Then I should see "Invalid count change."
    When I edit "Plates" to have an empty name
    Then I should see an unprocessable response

