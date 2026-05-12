Feature: Matching and claim lifecycle
  As a site user
  I want to claim a found item and have the owner approve the claim
  So that both found and lost items are marked found and the match lifecycle updates

  Background:
    Given a finder exists with email "finder@example.com"
    And a claimer exists with email "claimer@example.com"
    And there is a found item owned by "finder@example.com"
    And there is a lost item owned by "claimer@example.com"
    And a pending match exists for the found item claimed by "claimer@example.com"

  Scenario: Claimer submits a claim
    Given I am logged in as "claimer@example.com"
    When I claim the found item
    And the latest match should have status "pending"
    And the latest match should be claimed by "claimer@example.com"

  Scenario: Founder sees claim as "Matched" and approves it
    Given I am logged in as "finder@example.com"
    When I visit the dashboard
    Then I should see the match listed with label "Matched"
    When I approve the latest match
    Then the latest match should have status "approved"
    And the found item should have status "found"
    And the lost item should have status "found"

  Scenario: Founder sees claim as "Pending" and rejects it
    Given I am logged in as "finder@example.com"
    When I visit the dashboard
    Then I should see the match listed with label "Pending"
    When I reject the latest match
    Then the latest match should have status "rejected"
    And the found item should have status "active"
    And the lost item should have status "active"

  Scenario: Claimer resubmits a claim after rejection
    Given I am logged in as "claimer@example.com"
    When I claim the found item
    Then the latest match should have status "pending"
    And the latest match should be claimed by "claimer@example.com"

  Scenario: Claimer cannot create duplicate matches by claiming twice
    Given I am logged in as "claimer@example.com"
    When I claim the found item
    And I claim the found item
    Then there should be 1 match for the found item

  Scenario: Founder rejects and sees "Rejected" label on dashboard
    Given I am logged in as "finder@example.com"
    When I visit the dashboard
    Then I should see the match listed with label "Pending"
    When I reject the latest match
    Then I should see the match listed with label "Rejected"
    And the latest match should have status "rejected"

  Scenario: Claimer cannot claim after a match is approved
    Given I am logged in as "finder@example.com"
    When I visit the dashboard
    And I approve the latest match
    Then the latest match should have status "approved"
    Given I am logged in as "claimer@example.com"
    When I claim the found item
    Then there should be 1 match for the found item
    And the latest match should have status "approved"