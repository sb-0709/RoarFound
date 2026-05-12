Feature: Lost Item Management
  As a Columbia University student
  I want to report and manage my lost items
  So that others can help me find them

  Background:
    Given I am logged in as "ss1234@columbia.edu"

  Scenario: Report a lost item
    When I click "Post Lost Item"
    And I select "phone" from "Item Type"
    And I fill in "Description" with "Black iPhone with clear case"
    And I fill in "Location" with "Butler Library"
    And I fill in "Lost Date" with "2024-01-15"
    And I click "Submit Lost Item"
    Then I should see "Lost item posted successfully!"

  Scenario: View my lost items
    Given I post a new "lost" item
    When I visit the lost items page
    Then I should see "Black iPhone with clear case"
    And I should see "Butler Library"

  Scenario: Mark item as found
    Given I post a new "lost" item
    When I visit the lost items page
    And I click on the lost item
    And I click "Mark as Found"
    Then I should see "Item marked as found"
    And the item status should be "found"

  Scenario: Close a lost item post
    Given I post a new "lost" item
    When I visit the lost items page
    And I click on the lost item
    And I click "Close Listing"
    Then I should see "Lost item post closed"
    And the item status should be "closed"

  Scenario: View all lost items from all users
    Given I post a new "lost" item
    When I visit "/lost_items/all" 
    Then I should see "Black iPhone with clear case"
    And I should see "Butler Library"

  Scenario: View lost items feed
    Given I post a new "lost" item
    When I visit "/lost_items/feed"
    Then I should see "All Active Lost Items"

  Scenario: View someone else's lost item without action buttons
    Given someone else has posted a lost item
    When I visit that lost item's page
    Then I should see "MacBook Pro 15 inch"
    And I should not see "Mark as Found"
    And I should not see "Close Listing"

  Scenario: Fail to create lost item with invalid data
    When I click "Post Lost Item"
    And I fill in "Description" with ""
    And I click "Submit Lost Item"
    Then I should see "Description"
