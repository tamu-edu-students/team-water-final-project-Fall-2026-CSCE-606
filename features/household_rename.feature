Feature: Rename a household
  As a household administrator
  I want to rename my household
  So that its display name remains relevant

  Background:
    Given a household for notification delivery testing

  Scenario: An administrator renames the household
    When I rename the notification household to "New Roommate House"
    Then the notification household name should be "New Roommate House"

  Scenario: A regular member cannot rename the household
    Given I am logged in as "notification-member@example.com"
    When I rename the notification household to "Unauthorized Name"
    Then the notification household name should be "Notification House"

  Scenario: An administrator cannot submit an empty household name
    When I rename the notification household to ""
    Then the notification household name should be "Notification House"
