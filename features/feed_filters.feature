Feature: Feed search, filters and sorting
  As a user I want to filter and sort the found and lost feeds so I can find relevant items quickly.

  Background:
    Given I have a student account
    And I am logged in as "ss1234@columbia.edu"

  @found-feed
  Scenario: Filter found items by type
    Given the following found items exist:
      | item_type | description                  | location       | found_date  |
      | phone     | Black iPhone with case       | Lerner Hall    | 2025-11-06   |
      | wallet    | Pink purse                   | Dodge Fitness  | 2025-11-03   |
    When I visit the "found items feed" page
    And I filter the found feed with:
      | item_type | phone |
    Then I should see "Phone" on the page
    And I should not see "Wallet"

  @found-feed
  Scenario: Filter found items by partial location match (tokenized)
    Given the following found items exist:
      | item_type | description            | location                 | found_date  |
      | phone     | Phone near Lerner      | Lerner Alfredo Hall      | 2025-11-02   |
      | keys      | Keys at Lerner         | Lerner Hall              | 2025-11-04   |
      | laptop    | Laptop at Butler       | Butler Library           | 2025-11-01   |
    When I visit the "found items feed" page
    And I filter the found feed with:
      | location | Lerner |
    Then I should see "Phone"
    And I should see "Keys"
    And I should not see "Laptop"

  @found-feed
  Scenario: Filter found items by date range
    Given the following found items exist:
      | item_type | description      | location      | found_date  |
      | phone     | Old phone        | Butler        | 2025-10-01   |
      | phone     | Recent phone     | Butler        | 2025-11-05   |
    When I visit the "found items feed" page
    And I filter the found feed with:
      | start_date | 2025-11-01 |
      | end_date   | 2025-11-30 |
    Then I should see "Recent phone"
    And I should not see "Old phone"

  @found-feed
  Scenario: Sort found items by date ascending
    Given the following found items exist:
      | item_type | description      | location      | found_date  |
      | phone     | Newer phone      | Butler        | 2025-11-06   |
      | phone     | Older phone      | Butler        | 2025-11-01   |
    When I visit the "found items feed" page
    And I filter the found feed with:
      | sort | date_asc |
    Then "Older phone" should appear before "Newer phone" in the found feed

  @found-feed
  Scenario: Sort found items by date descending (newest first)
    Given the following found items exist:
      | item_type | description      | location      | found_date  |
      | phone     | Newer phone      | Butler        | 2025-11-06   |
      | phone     | Older phone      | Butler        | 2025-11-01   |
    When I visit the "found items feed" page
    And I filter the found feed with:
      | sort | date_desc |
    Then "Newer phone" should appear before "Older phone" in the found feed

  @lost-feed
  Scenario: Filter lost items by type and clear filters
    Given the following lost items exist:
      | item_type | description      | location      | lost_date   |
      | wallet    | Leather wallet   | Lerner Hall   | 2025-11-03   |
      | backpack  | Blue backpack    | Butler        | 2025-11-02   |
    When I visit the "lost items feed" page
    And I filter the lost feed with:
      | item_type | wallet |
    Then I should see "Leather wallet"
    When I click "Clear"
    Then I should see "Blue backpack"

  @lost-feed
  Scenario: Filter lost items by partial location match (tokenized)
    Given the following lost items exist:
      | item_type | description       | location               | lost_date  |
      | phone     | Phone near Lerner  | Lerner Alfredo Hall    | 2025-11-02  |
      | keys      | Keys at Lerner    | Lerner Hall            | 2025-11-04  |
      | laptop    | Laptop at Butler  | Butler Library         | 2025-11-01  |
    When I visit the "lost items feed" page
    And I filter the lost feed with:
      | location | Lerner |
    Then I should see "Phone"
    And I should see "Keys"
    And I should not see "Laptop"

  @lost-feed
  Scenario: Filter lost items by date range
    Given the following lost items exist:
      | item_type | description      | location      | lost_date  |
      | phone     | Old lost phone   | Butler        | 2025-10-01   |
      | phone     | Recent lost phone| Butler        | 2025-11-05   |
    When I visit the "lost items feed" page
    And I filter the lost feed with:
      | start_date | 2025-11-01 |
      | end_date   | 2025-11-30 |
    Then I should see "Recent lost phone"
    And I should not see "Old lost phone"

  @lost-feed
  Scenario: Sort lost items by date ascending
    Given the following lost items exist:
      | item_type | description      | location      | lost_date  |
      | phone     | Newer lost phone | Butler        | 2025-11-06   |
      | phone     | Older lost phone | Butler        | 2025-11-01   |
    When I visit the "lost items feed" page
    And I filter the lost feed with:
      | sort | date_asc |
    Then "Older lost phone" should appear before "Newer lost phone" in the lost feed

  @lost-feed
  Scenario: Sort lost items by date descending (newest first)
    Given the following lost items exist:
      | item_type | description      | location      | lost_date  |
      | phone     | Newer lost phone | Butler        | 2025-11-06   |
      | phone     | Older lost phone | Butler        | 2025-11-01   |
    When I visit the "lost items feed" page
    And I filter the lost feed with:
      | sort | date_desc |
    Then "Newer lost phone" should appear before "Older lost phone" in the lost feed
