Feature: Notifications
  As a user
  I want to view and mark notifications as read
  So I can keep track of claims and decisions

  Background:
    Given I log in as "ss1111@columbia.edu"

  # A claimer requests my item -> I (the poster) get a notification
  Scenario: See a new claim request notification and mark it read
    Given another user has claimed my found item "Brown Wallet"
    When I go to my notifications
    Then I should see a notification containing "New claim request"
    And the latest notification should be unread
    When I mark the first notification as read
    Then the latest notification should be marked read

  # My claim gets decided -> I (the claimer) get a notification
  Scenario Outline: See a claim decision notification and mark it read
    Given my claim on "<item_desc>" has been "<decision>"
    When I go to my notifications
    Then I should see a notification containing "<decision>"
    And the latest notification should be unread
    When I mark the first notification as read
    Then the latest notification should be marked read

    Examples:
      | item_desc        | decision  |
      | Silver MacBook   | approved  |
      | iPhone 13 Pro    | rejected  |