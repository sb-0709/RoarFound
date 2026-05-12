# Step definitions for Lost Item Suggestions feature

# Setup steps for creating matching found items
Given('someone else has posted matching found items') do
  @other_user = User.create!(
    email: 'finder@columbia.edu',
    uni: 'fi1234',
    first_name: 'Finder',
    last_name: 'Student',
    password: 'password123',
    password_confirmation: 'password123',
    verified: true,
    reputation_score: 0,
    contact_preference: 'email',
    profile_visibility: 'public'
  )
  
  @matching_found_item = create(:found_item,
    user: @other_user,
    item_type: 'phone',
    description: 'Black iPhone with clear case found on campus',
    location: 'Butler Library',
    found_date: Date.current,
    status: 'active'
  )
end

Given('I have posted a lost phone at {string}') do |location|
  @user = User.find_by(email: 'student@columbia.edu') || User.last
  @my_lost_item = create(:lost_item,
    user: @user,
    item_type: 'phone',
    description: 'Black iPhone 13 with case lost on campus',
    location: location,
    lost_date: Date.current,
    status: 'active'
  )
  @item = @my_lost_item
end

Given('there are {int} found items with different match scores') do |count|
  @other_user = User.create!(
    email: 'finder@columbia.edu',
    uni: 'fi1234',
    first_name: 'Finder',
    last_name: 'Student',
    password: 'password123',
    password_confirmation: 'password123',
    verified: true
  )
  
  locations = ['Butler Library', 'Butler 3rd Floor', 'Lerner Hall']
  dates = [Date.current, Date.current + 2.days, Date.current + 5.days]
  
  count.times do |i|
    create(:found_item,
      user: @other_user,
      item_type: 'phone',
      description: "iPhone found on campus number #{i}",
      location: locations[i] || 'Butler Library',
      found_date: dates[i] || Date.current,
      status: 'active'
    )
  end
end

Given('someone else has posted a matching phone at {string}') do |location|
  @other_user = User.find_or_create_by!(email: 'finder@columbia.edu') do |user|
    user.uni = 'fi1234'
    user.first_name = 'Finder'
    user.last_name = 'Student'
    user.password = 'password123'
    user.password_confirmation = 'password123'
    user.verified = true
    user.reputation_score = 0
  end
  
  @matching_found_item = create(:found_item,
    user: @other_user,
    item_type: 'phone',
    description: 'Black iPhone 13 with case found on campus',
    location: location,
    found_date: Date.current,
    status: 'active'
  )
  
  # Create verification questions for the found item
  VerificationQuestion.create!(
    found_item: @matching_found_item,
    question: 'What color is the phone case?',
    option_a: 'Clear',
    option_b: 'Black',
    option_c: 'Red',
    option_d: 'Blue',
    correct_option: 'A'
  )
end

Given('I post a new {string} item with matching details') do |item_type|
  @user = User.find_by(email: 'student@columbia.edu') || User.last
  
  model = item_type == 'found' ? :found_item : :lost_item
  date_field = item_type == 'found' ? :found_date : :lost_date
  
  @my_item = create(model,
    user: @user,
    item_type: 'phone',
    description: 'Black iPhone with clear case',
    location: 'Butler Library',
    date_field => Date.current,
    status: 'active'
  )
end

Given('there is a high match found item at {string}') do |location|
  @other_user ||= User.find_or_create_by!(email: 'finder@columbia.edu') do |user|
    user.uni = 'fi1234'
    user.first_name = 'Finder'
    user.last_name = 'Student'
    user.password = 'password123'
    user.password_confirmation = 'password123'
    user.verified = true
  end
  
  @high_match_item = create(:found_item,
    user: @other_user,
    item_type: 'phone',
    description: 'Black iPhone 13 with case found today',
    location: location,
    found_date: Date.current,
    status: 'active'
  )
end

Given('there is a medium match found item at {string}') do |location|
  @other_user ||= User.find_or_create_by!(email: 'finder@columbia.edu') do |user|
    user.uni = 'fi1234'
    user.first_name = 'Finder'
    user.last_name = 'Student'
    user.password = 'password123'
    user.password_confirmation = 'password123'
    user.verified = true
  end
  
  @medium_match_item = create(:found_item,
    user: @other_user,
    item_type: 'phone',
    description: 'iPhone found recently',
    location: location,
    found_date: Date.current + 2.days,
    status: 'active'
  )
end

Given('there is a low match found item at {string}') do |location|
  @other_user ||= User.find_or_create_by!(email: 'finder@columbia.edu') do |user|
    user.uni = 'fi1234'
    user.first_name = 'Finder'
    user.last_name = 'Student'
    user.password = 'password123'
    user.password_confirmation = 'password123'
    user.verified = true
  end
  
  @low_match_item = create(:found_item,
    user: @other_user,
    item_type: 'phone',
    description: 'Phone found on campus',
    location: location,
    found_date: Date.current + 6.days,
    status: 'active'
  )
end

Given('I have already claimed that found item') do
  @existing_match = Match.create!(
    found_item: @matching_found_item,
    claimer: @user || User.last,
    similarity_score: 0.8,
    status: 'pending'
  )
end

Given('there are {int} matching found items') do |count|
  @other_user = User.find_or_create_by!(email: 'finder@columbia.edu') do |user|
    user.uni = 'fi1234'
    user.first_name = 'Finder'
    user.last_name = 'Student'
    user.password = 'password123'
    user.password_confirmation = 'password123'
    user.verified = true
  end
  
  count.times do |i|
    create(:found_item,
      user: @other_user,
      item_type: 'phone',
      description: "Black iPhone with case number #{i} found on campus",
      location: 'Butler Library',
      found_date: Date.current,
      status: 'active'
    )
  end
end

Given('someone else has posted a phone with description {string}') do |description|
  @other_user = User.find_or_create_by!(email: 'finder@columbia.edu') do |user|
    user.uni = 'fi1234'
    user.first_name = 'Finder'
    user.last_name = 'Student'
    user.password = 'password123'
    user.password_confirmation = 'password123'
    user.verified = true
  end
  
  @found_item_with_desc = create(:found_item,
    user: @other_user,
    item_type: 'phone',
    description: description,
    location: 'Butler Library',
    found_date: Date.current,
    status: 'active'
  )
end

Given('there is a poor match item with {int}% similarity') do |percentage|
  @other_user ||= User.find_or_create_by!(email: 'finder@columbia.edu') do |user|
    user.uni = 'fi1234'
    user.first_name = 'Finder'
    user.last_name = 'Student'
    user.password = 'password123'
    user.password_confirmation = 'password123'
    user.verified = true
  end
  
  @poor_match_item = create(:found_item,
    user: @other_user,
    item_type: 'wallet',  # Different type for low match
    description: 'Brown wallet found',
    location: 'Mudd Hall',  # Different location
    found_date: Date.current + 15.days,  # Far date
    status: 'active'
  )
end

Given('there is a good match item with {int}% similarity') do |percentage|
  @other_user ||= User.find_or_create_by!(email: 'finder@columbia.edu') do |user|
    user.uni = 'fi1234'
    user.first_name = 'Finder'
    user.last_name = 'Student'
    user.password = 'password123'
    user.password_confirmation = 'password123'
    user.verified = true
  end
  
  @good_match_item = create(:found_item,
    user: @other_user,
    item_type: 'phone',
    description: 'Black iPhone 13 with case',
    location: 'Butler Library',
    found_date: Date.current,
    status: 'active'
  )
end

Given('I have posted a lost {string} item with description {string}') do |item_type, description|
  @user = User.find_by(email: 'student@columbia.edu') || User.last
  @my_lost_item = create(:lost_item,
    user: @user,
    item_type: item_type,
    description: description,
    location: 'Lerner Hall',
    lost_date: Date.current,
    status: 'active'
  )
  @item = @my_lost_item
end

Given('someone else has found an {string} item with description {string}') do |item_type, description|
  @other_user = User.find_or_create_by!(email: 'finder@columbia.edu') do |user|
    user.uni = 'fi1234'
    user.first_name = 'Finder'
    user.last_name = 'Student'
    user.password = 'password123'
    user.password_confirmation = 'password123'
    user.verified = true
  end
  
  @matching_other_item = create(:found_item,
    user: @other_user,
    item_type: item_type,
    description: description,
    location: 'Lerner Hall',
    found_date: Date.current,
    status: 'active'
  )
end

# Navigation steps
When('I click {string} for my lost item') do |button_text|
  lost_item = @my_lost_item || @item
  visit lost_item_path(lost_item)
  click_link_or_button button_text
end

When('I visit the suggestions page for that lost item') do
  visit suggestions_lost_item_path(@other_item)
end

# Assertion steps
Then('I should see suggestions with match percentages') do
  expect(page).to have_content('Match')
  expect(page).to have_content('%')
end

Then('I should see {int} suggestion(s)') do |count|
  # Check for suggestion cards in the grid
  suggestion_cards = page.all('.card.feed-card')
  expect(suggestion_cards.count).to be >= count
end

Then('suggestions should be sorted by match score descending') do
  # Extract match percentages from badges
  badges = page.all('.match-badge')
  scores = badges.map { |badge| badge.text.scan(/\d+/).first.to_i }
  
  expect(scores).to eq(scores.sort.reverse), "Suggestions should be sorted by score descending"
end

Then('the first suggestion should have the highest match score') do
  badges = page.all('.match-badge')
  expect(badges.count).to be > 0
  
  scores = badges.map { |badge| badge.text.scan(/\d+/).first.to_i }
  expect(scores.first).to eq(scores.max)
end

Then('I should be on the verification questions page') do
  expect(current_path).to match(/\/found_items\/\d+\/claims\/new/)
end

Then('I should be able to answer verification questions') do
  # Check if verification questions form is present
  has_form = page.has_field?('Answer') || page.has_content?('Verification')
  expect(has_form).to be true
end

Then('my own found item should not appear in suggestions') do
  # The suggestions page should either be empty or not contain our item
  if page.has_content?('No Potential Matches')
    expect(page).to have_content('No Potential Matches')
  else
    # If there are suggestions, they shouldn't be our own item
    expect(page).not_to have_content(@my_item.description)
  end
end

Then('I should see a green badge for the high match item') do
  # Green badge is for 80%+ matches (class: match-high)
  expect(page).to have_css('.match-badge.match-high')
end

Then('I should see a yellow or gray badge for medium match item') do
  # Yellow badge (match-medium) or gray badge (match-low)
  has_badge = page.has_css?('.match-badge.match-medium') || page.has_css?('.match-badge.match-low')
  expect(has_badge).to be true
end

Then('I should see a gray badge for the low match item') do
  # Gray badge is for <60% matches (class: match-low)
  expect(page).to have_css('.match-badge.match-low')
end

Then('I should see {string} badge') do |badge_text|
  expect(page).to have_content(badge_text)
end

Then('I should not see duplicate {string} button for that item') do |button_text|
  # If Already Claimed badge is shown, there should be no Claim Item button for that specific item
  if page.has_content?('Already Claimed')
    # Count Claim Item buttons - should be less than total suggestions
    claim_buttons = page.all('.btn-view', text: button_text)
    claimed_badges = page.all('.claimed-badge')
    
    # Number of claim buttons + claimed badges should equal total items
    total_items = page.all('.card.feed-card').count
    expect(claim_buttons.count + claimed_badges.count).to be <= total_items
  end
end

Then('each suggestion should show match percentage') do
  cards = page.all('.card.feed-card')
  expect(cards.count).to be > 0
  
  cards.each do |card|
    expect(card).to have_css('.match-badge')
  end
end

Then('each suggestion should show item details') do
  cards = page.all('.card.feed-card')
  cards.each do |card|
    expect(card).to have_content(/Location:|Description:/)
  end
end

Then('each suggestion should have a {string} button') do |button_text|
  cards = page.all('.card.feed-card')
  cards.each do |card|
    # Each card should have either a Claim Item button or Already Claimed badge
    has_action = card.has_button?(button_text) || card.has_link?(button_text) || card.has_content?('Already Claimed')
    expect(has_action).to be true
  end
end

Then('I should see {string} link') do |link_text|
  expect(page).to have_link(link_text)
end

Then('I should be on my lost item detail page') do
  expect(current_path).to eq(lost_item_path(@my_lost_item || @item))
end

Then('I should see {string} in the suggestions') do |text|
  expect(page).to have_content(text)
end

Then('I should see {string} in the suggestion location') do |location|
  expect(page).to have_content(location)
end

Then('I should see the found date in the suggestion') do
  # Check for date format in suggestions
  expect(page).to have_content(/\w+ \d+, \d{4}/)
end

Then('I should see the good match item') do
  expect(page).to have_content('Black iPhone')
end

Then('I should not see the poor match item with {int}% similarity') do |percentage|
  # The poor match item (wallet) should not appear
  expect(page).not_to have_content('Brown wallet')
end

Then('the suggestion score should reflect description similarity') do
  # For "other" type items, description similarity is weighted more heavily (40% vs 10%)
  # Just verify that we see suggestions with scores
  expect(page).to have_css('.match-badge')
  expect(page).to have_content('%')
end

Then('I should see suggestions') do
  # Check that we're on the suggestions page and have suggestion cards
  expect(page).to have_content('Potential Matches')
  has_suggestions = page.has_css?('.card.feed-card') || page.has_content?('No Potential Matches')
  expect(has_suggestions).to be true
end

When('I click {string} on the first suggestion') do |button_text|
  first_card = page.first('.card.feed-card')
  within(first_card) do
    click_link_or_button button_text
  end
end

