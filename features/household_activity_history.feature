Feature: Household activity history
  As a roommate
  I want to view household activity history
  So that I can keep track of shared household changes

  Background:
    Given a household for notification delivery testing

  Scenario: Activity history is accessible from House Hub
    When I open House Hub for activity history
    Then the activity history modal should be available

  Scenario: A new expense appears in activity history
    When the notification admin creates a shared expense
    And I request the household activity history
    Then the activity history should contain "Electricity Bill"

  Scenario: A new chore appears in activity history
    When the notification admin assigns a chore to a roommate
    And I request the household activity history
    Then the activity history should contain "Clean Shared Kitchen"

  Scenario: A rule proposal appears in activity history
    When the notification admin proposes a household rule
    And I request the household activity history
    Then the activity history should contain "Quiet Evenings"

  Scenario: Activity history can be filtered by category
    When the notification admin creates a shared expense
    And the notification admin assigns a chore to a roommate
    And I filter household activity history by "expenses"
    Then all returned household activities should belong to "expenses"

  Scenario: Regular members can view activity history
    Given I am logged in as "notification-member@example.com"
    When I open House Hub for activity history
    Then the activity history modal should be available
