Feature: User trust level appears on dashboard
  As a user of FoundIt
  I want my trust level to reflect my reputation score
  So that I understand my community standing

  Scenario Outline: Dashboard shows the user's reputation level correctly
    Given I am logged in as "tr1234@columbia.edu"
    And my reputation score is <score>
    When I visit the "dashboard" page
    Then I should see "<label>"

    Examples:
      | score | label             |
      | 0     | Community Member        |
      | 3     | Community Member        |
      | 10    | Good Samaritan    |
      | 15    | Good Samaritan    |