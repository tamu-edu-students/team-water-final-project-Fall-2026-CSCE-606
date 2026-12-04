Feature: Reserve household resources
  As a roommate
  I want to reserve shared resources without conflicting with others
  So that we can plan our household time together

  Background:
    Given a reservation household with a shared study room
    And I am signed in as the reservation member

  Scenario: Book a free slot and see it in the calendar
    When I book the study room from "10:00" to "11:00"
    Then I should see the reservation confirmation
    And my study room booking appears in the household calendar

  Scenario: Explain an overlapping booking
    Given my roommate booked the study room from "10:00" to "11:00"
    When I book the study room from "10:30" to "11:30"
    Then I should see who already booked the slot
    And the study room has 1 reservation

  Scenario: Allow back-to-back reservations
    Given my roommate booked the study room from "10:00" to "11:00"
    When I book the study room from "11:00" to "12:00"
    Then I should see the reservation confirmation
    And the study room has 2 reservations

  Scenario: Cancel my reservation and release the slot
    When I book the study room from "10:00" to "11:00"
    And I cancel my study room reservation
    Then the study room has 0 reservations
    And my cancelled reservation is absent from the calendar

  Scenario: Do not change another roommate's booking
    Given my roommate booked the study room from "10:00" to "11:00"
    When I try to cancel my roommate's study room reservation
    Then the reservation action is forbidden
    And the study room has 1 reservation

  Scenario: Keep other households private
    Given a private reservation household I do not belong to
    When I open the private household reservations
    Then the private reservation page is not found
