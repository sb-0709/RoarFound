Feature: Found Item Management
  As a student who found something
  I want to post details about the found item
  So that I can help return it to its owner

  Background:
    Given I log in as "ss1111@columbia.edu"

  Scenario: Post Found Item Successfully Without Adding Verification Questions
    Given I am on the new found item page
    When I select "phone" option from "Item Type"
    And I fill in "Description" field with "iPhone 13 Pro with blue case, found near Butler Library"
    And I fill in "Location" field with "Butler Library"
    And I fill in "Date Found" field with "2024-01-15"
    And I click on "Next"
    And I choose to skip adding verification questions
    Then I should be redirected to the found items feed page
    And I should see "✅ Item posted successfully without verification questions." banner popup on top
    And I should see "iPhone 13 Pro" on the screen
  
  Scenario: Post Found Item Successfully With Verification Questions
    Given I am on the new found item page
    When I select "wallet" option from "Item Type"
    And I fill in "Description" field with "Brown leather wallet found near Hamilton Hall"
    And I fill in "Location" field with "Hamilton Hall"
    And I fill in "Date Found" field with "2024-02-10"
    And I click on "Next"
    Then I should be on the add verification questions page
    When I fill in "Question 1 Text" field with "What color is the wallet?"
    And I fill in "Option A" field with "Brown"
    And I fill in "Option B" field with "Black"
    And I fill in "Option C" field with "Blue"
    And I fill in "Option D" field with "Red"
    And I select "A" from "Correct Option"
    And I click on "Save Questions"
    Then I should be redirected to the found items feed page
    And I should see "✅ Item posted with verification questions!" banner popup on top


  Scenario: View Found Item Details on Show Page
    Given a found item exists
    When I visit the found items index page
    Then I should see the list of found items
    And I should see each found item’s type, location, date, and status

  Scenario: Manage Found Item Posts From Index Page
    Given I have posted a found item "iPhone 13 Pro"
    When I visit my found items index page
    Then I should see "iPhone 13 Pro" on the found items list
    When I click on the "iPhone 13 Pro" item link
    And I click on "Mark as Returned"
    Then I should see "🎉 Item marked as returned! Reputation +5." banner popup on top
    And the found item's status should be "returned"
    And my reputation score should increase by 5

  Scenario: Close Found Item Post From Index Page
    Given I have posted a found item "iPhone 13 Pro"
    When I visit my found items index page
    Then I should see "iPhone 13 Pro" on the found items list
    When I click on the "iPhone 13 Pro" item link
    And I click on "Close Listing"
    Then I should see "📦 Listing closed successfully." banner popup on top
    And the found item's status should be "closed"

  Scenario: View Found Item Status
    Given I have posted a found item "iPhone 13 Pro"
    When I visit the found item show page
    Then I should see the found item details on the page
    And I should see "Active" status for the found item

  Scenario: Close Found Item Post
    Given I have posted a found item "iPhone 13 Pro"
    When I visit the found item show page
    And I click on "Close Listing"
    Then I should see "📦 Listing closed successfully." banner popup on top
    And the found item's status should be "closed"

  Scenario: Manage Found Item Posts
    Given I have posted a found item "iPhone 13 Pro"
    When I visit the found item show page
    And I click on "Mark as Returned"
    Then I should see "🎉 Item marked as returned! Reputation +5." banner popup on top
    And the found item's status should be "returned"
    And my reputation score should increase by 5

  Scenario: Do not show Mark as Returned or Close Listing for returned items
    Given I have a found item "iPhone 13 Pro" with status "returned"
    When I visit my found items index page
    Then I should see "iPhone 13 Pro" on the found items list
    When I click on the "iPhone 13 Pro" item link
    Then I should not see the "Mark as Returned" button
    And I should not see the "Close Listing" button

  Scenario: Do not show Mark as Returned or Close Listing for closed items
    Given I have a found item "MacBook Air" with status "closed"
    When I visit my found items index page
    Then I should see "MacBook Air" on the found items list
    When I click on the "MacBook Air" item link
    Then I should not see the "Mark as Returned" button
    And I should not see the "Close Listing" button

  Scenario: View All Found Items Feed
    Given multiple users have posted found items
    When I visit the public found items feed page
    Then I should see found items from multiple users
    And I should see each found item’s description, location, date, and "Posted by" email
    And I should not see the "Claim Item" button for my own items
    But I should see the "Claim Item" button for items posted by others

  Scenario: Claim Someone Else’s Found Item (No Verification Questions)
    Given another user has posted a found item "Silver MacBook"
    When I visit the public found items feed page
    And I click on "Claim Item" for "Silver MacBook"
    Then I should be on the claim form page
    When I fill in "Describe your lost item (required)" with "It has a dent on the right corner"
    And I click on "Submit Claim"
    Then I should see "✅ Claim submitted! It has been sent to the founder for approval." banner popup on top

  Scenario: Claim Someone Else’s Found Item (With Verification Questions)
    Given another user has posted a found item "Brown Wallet" with verification questions
    When I visit the public found items feed page
    And I click on "Claim Item" for "Brown Wallet"
    Then I should be on the claim form page
    And I should see the verification questions displayed
    When I answer the verification questions correctly
    And I click on "Submit Claim"
    Then I should see "✅ Claim submitted! It has been sent to the founder for approval." banner popup on top

  Scenario: Claim a Found Item but Fail Verification
    Given another user has posted a found item "Brown Wallet" with verification questions
    When I visit the public found items feed page
    And I click on "Claim Item" for "Brown Wallet"
    Then I should be on the claim form page
    And I should see the verification questions displayed
    When I choose incorrect answers for the verification questions
    And I click on "Submit Claim"
    Then I should see "❌ Verification failed. You must answer at least 50% of the questions correctly." banner popup on top

  Scenario: Founder views claim details and claimer's answers and approves the claim
    Given another user has posted a found item "Brown Wallet" with verification questions
    When I visit the public found items feed page
    And I click on "Claim Item" for "Brown Wallet"
    Then I should be on the claim form page
    And I should see the verification questions displayed
    When I answer the verification questions correctly
    And I click on "Submit Claim"
    Then I should see "✅ Claim submitted! It has been sent to the founder for approval." banner popup on top
    When I log in as the poster of the found item
    When I visit the match details page for the found item
    And I should see their answers marked as correct or wrong
    And I should see the "Approve Claim" and "Reject Claim" buttons
    When I click on "Approve Claim"
    Then the match status should be "approved"

  Scenario: Founder views claim details and claimer's answers and rejects the claim
    Given another user has posted a found item "Brown Wallet" with verification questions
    When I visit the public found items feed page
    And I click on "Claim Item" for "Brown Wallet"
    Then I should be on the claim form page
    And I should see the verification questions displayed
    When I answer the verification questions correctly
    And I click on "Submit Claim"
    Then I should see "✅ Claim submitted! It has been sent to the founder for approval." banner popup on top
    When I log in as the poster of the found item
    When I visit the match details page for the found item
    And I should see their answers marked as correct or wrong
    And I should see the "Approve Claim" and "Reject Claim" buttons
    When I click on "Reject Claim"
    Then the match status should be "rejected"
    
