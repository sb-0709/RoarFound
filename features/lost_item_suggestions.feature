Feature: Smart Suggestions for Lost Items
  As a Columbia University student who lost something
  I want to see potential matches from found items
  So that I can quickly find my lost item

  Background:
    Given I am logged in as "student@columbia.edu"

  Scenario: View suggestions for lost item
    Given I post a new "lost" item
    And someone else has posted matching found items
    When I visit the lost items page
    And I click on the lost item
    And I click "Show Potential Matches"
    Then I should see "Potential Matches"
    And I should see suggestions with match percentages

  Scenario: Suggestions sorted by relevance
    Given I have posted a lost phone at "Butler Library"
    And there are 3 found items with different match scores
    When I click "Show Potential Matches" for my lost item
    Then I should see 3 suggestions
    And suggestions should be sorted by match score descending
    And the first suggestion should have the highest match score

  Scenario: Claim item from suggestions page
    Given I have posted a lost phone at "Butler Library"
    And someone else has posted a matching phone at "Butler Library"
    When I click "Show Potential Matches" for my lost item
    And I click "Claim Item" on the first suggestion
    Then I should be on the verification questions page
    And I should be able to answer verification questions

  Scenario: No suggestions available
    Given I post a new "lost" item
    When I visit the lost items page
    And I click on the lost item
    And I click "Show Potential Matches"
    Then I should see "No Potential Matches Found"
    And I should see "couldn't find any items that match"
    And I should see "Browse All Found Items"

  Scenario: User cannot view others' suggestions
    Given someone else has posted a lost item
    When I visit the suggestions page for that lost item
    Then I should see "You can only view suggestions for your own lost items"
    And I should not see "Potential Matches"

  Scenario: Suggestions exclude own found items
    Given I post a new "lost" item
    And I post a new "found" item with matching details
    When I click "Show Potential Matches" for my lost item
    Then I should see "No Potential Matches Found"
    And my own found item should not appear in suggestions

  Scenario: Match percentage display with color coding
    Given I have posted a lost phone at "Butler Library"
    And there is a high match found item at "Butler Library"
    And there is a medium match found item at "Butler 3rd Floor"
    And there is a low match found item at "Lerner Hall"
    When I click "Show Potential Matches" for my lost item
    Then I should see a green badge for the high match item
    And I should see a yellow or gray badge for medium match item
    And I should see a gray badge for the low match item

  Scenario: Already claimed item shows badge
    Given I have posted a lost phone at "Butler Library"
    And someone else has posted a matching phone at "Butler Library"
    And I have already claimed that found item
    When I click "Show Potential Matches" for my lost item
    Then I should see "Already Claimed" badge
    And I should not see duplicate "Claim Item" button for that item

  Scenario: View suggestions with multiple matches
    Given I have posted a lost phone at "Butler Library"
    And there are 5 matching found items
    When I click "Show Potential Matches" for my lost item
    Then I should see 5 suggestions
    And each suggestion should show match percentage
    And each suggestion should show item details
    And each suggestion should have a "Claim Item" button

  Scenario: Navigate back from suggestions page
    Given I have posted a lost phone at "Butler Library"
    When I click "Show Potential Matches" for my lost item
    Then I should see "Back to Lost Item" link
    When I click "Back to Lost Item"
    Then I should be on my lost item detail page

  Scenario: Suggestions show relevant item details
    Given I have posted a lost phone at "Butler Library"
    And someone else has posted a phone with description "Blue iPhone 13"
    When I click "Show Potential Matches" for my lost item
    Then I should see "Blue iPhone 13" in the suggestions
    And I should see "Butler Library" in the suggestion location
    And I should see the found date in the suggestion

  Scenario: Filter suggestions by minimum threshold
    Given I have posted a lost phone at "Butler Library"
    And there is a poor match item with 20% similarity
    And there is a good match item with 80% similarity
    When I click "Show Potential Matches" for my lost item
    Then I should see the good match item
    And I should not see the poor match item with 20% similarity

  Scenario: View suggestions for "other" type items
    Given I have posted a lost "other" item with description "Blue wool scarf"
    And someone else has found an "other" item with description "Knitted blue scarf"
    When I click "Show Potential Matches" for my lost item
    Then I should see suggestions
    And the suggestion score should reflect description similarity

