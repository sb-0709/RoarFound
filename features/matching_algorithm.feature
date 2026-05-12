Feature: Background matching for lost items
  As a student who lost something
  I want the system to suggest potential matches
  So that I can quickly find my item

  Background:
    Given I log in as "ss1111@columbia.edu"

  Scenario: Background job finds a potential match for my lost item
    Given another user has posted an active found item "Silver MacBook" of type "laptop" at "Butler Library" on "2024-01-10"
    And I have recorded a lost item "Silver MacBook" of type "laptop" at "Butler Library" on "2024-01-10"
    When background matching runs for that lost item
    And background matching runs for that found item
    Then a pending match should exist between my lost item and that found item
    And I should have a "match_found" notification about my lost item
