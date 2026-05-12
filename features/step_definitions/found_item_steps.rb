# frozen_string_literal: true

# --------------------------------------------------
# Authentication
# --------------------------------------------------
Given('I log in as {string}') do |email|
    uni = email.split('@').first
  
    @user = User.find_or_create_by!(email: email) do |u|
      u.password = 'password'
      u.uni = uni
      u.verified = true
      u.first_name = "Student"
      u.last_name = "User"
      u.email = email
    end
  
    @user.update!(verified: true) if @user.has_attribute?(:verified)
  
    visit login_path
    fill_in 'Columbia Email', with: @user.email
    fill_in 'Password', with: @user.password
    click_button 'Log In'
  end
  
  
  # --------------------------------------------------
  # Create a Found Item
  # --------------------------------------------------
  Given('I am on the new found item page') do
    visit new_found_item_path
  end
  
  When('I select {string} option from {string}') do |value, field|
    select value, from: field
  end
  
  When('I fill in {string} field with {string}') do |field, value|
    fill_in field, with: value
  end
  
  When('I optionally add a photo URL for the found item') do
    fill_in 'Photo URLs (optional)', with: 'https://example.com/photo.jpg'
  end
  
  When('I click on {string}') do |button_text|
    if button_text == 'Submit Claim'
      button = find_button(button_text, disabled: true)
      button.click
    elsif ['✅ Approve Claim', '❌ Reject Claim'].include?(button_text)
      accept_confirm { click_button(button_text) }
    else
      click_button(button_text)
    end
  end
  
  Then('I should be redirected to the found item show page') do
    expect(page.current_path).to match(%r{/found_items/\d+})
  end
  
  Then("I should be redirected to the found items feed page") do
    expect(current_path).to eq(feed_found_items_path)
  end
  
  Then('I should be on the add verification questions page') do
    expect(page).to have_content('Add Verification Questions')
    expect(page).to have_button('Save Questions')
  end
  
  Then('I should see {string} on the screen') do |text|
    expect(page).to have_content(text)
  end
  
  Then('I should see {string} banner popup on top') do |message|
    banner_selector = '.flash, .notice, .alert, .alert-success, .alert-danger, #flash'
    
    if page.has_css?(banner_selector)
      within(banner_selector, match: :first) do
        expect(page).to have_text(message)
      end
    else
      # fallback: just check whole page if flash container missing
      expect(page).to have_text(message)
    end
  end 
  
  When("I choose to skip adding verification questions") do
    if page.has_button?("Skip")
      click_button "Skip"
    else
      click_button "Submit Found Item" if page.has_button?("Submit Found Item")
    end
  end
  
  # --------------------------------------------------
  # Verification Questions (Add / Save)
  # --------------------------------------------------
  When('I click on the add question button') do
    find('#add-question').click
  end
  
  Then('I can add questions') do
    expect(page).to have_button('➕ Add Question', visible: true)
    expect(page).to have_content('Question Text', wait: true)
  end
  
  Then('I can save questions I added') do
    expect(page).to have_button('Save Questions', visible: true)
  end
  
  When('I fill {string} with {string}') do |field, value|
    fill_in field, with: value
  end
  
  When('I select option {string} from {string}') do |option, field|
    select option, from: field
  end
  
  
  # --------------------------------------------------
  # View Found Item Details
  # --------------------------------------------------
  Then('I should see the found item details on the page') do
    expect(page).to have_content('Item Type')
    expect(page).to have_content('Description')
    expect(page).to have_content('Location Found')
    expect(page).to have_content('Date Found')
  end
  
  When('I visit the found item show page') do
    visit found_item_path(@found_item)
  end
  
  Then('I should see the found item details') do
    expect(page).to have_content(@found_item.description)
    expect(page).to have_content(@found_item.location)
  end
  
  Then('I should see "Active" status for the found item') do
    expect(page).to have_content('Active')
  end
  
  
  # --------------------------------------------------
  # Found Items Index Page
  # --------------------------------------------------
  Given('a found item exists') do
    user = @user || User.create!(email: 'ss2222@columbia.edu', password: 'password', uni: 'ss2222', first_name: "Other", last_name: "User")
    @found_item = FoundItem.create!(
      user: user,
      item_type: 'wallet',
      description: 'Black wallet',
      location: 'Low Library',
      found_date: Date.today,
      status: 'active'
    )
  end
  
  When('I visit the found items index page') do
    visit found_items_path
  end
  
  Then('I should see the list of found items') do
    expect(page).to have_css('.found-card')
    expect(page).to have_content('My Found Items')
  end
  
  Then('I should see each found item’s type, location, date, and status') do
    expect(page).to have_content('Wallet')
    expect(page).to have_content('Low Library')
    expect(page).to have_content('Active')
  end
  
  
  # --------------------------------------------------
  # Manage Found Item Posts
  # --------------------------------------------------
  Given('I have posted a found item {string}') do |item_name|
    @found_item = (@user || User.first).found_items.create!(
      item_type: 'phone',
      description: item_name,
      location: 'Butler Library',
      found_date: Date.today,
      status: 'active'
    )
  end
  
  When('I visit my found items index page') do
    visit found_items_path
  end
  
  Then('I should see {string} on the found items list') do |item_name|
    expect(page).to have_content(item_name)
  end
  
  When('I click on the {string} item link') do |item_name|
    click_link item_name
  end
  
  Then("the found item's status should be {string}") do |expected_status|
    @found_item.reload
    expect(@found_item.status.downcase).to eq(expected_status.downcase)
  end
  
  Then('my reputation score should increase by {int}') do |points|
    expect(@user.reload.reputation_score).to be >= points
  end
  
  
  # --------------------------------------------------
  # Hide Buttons for Returned / Closed Items
  # --------------------------------------------------
  Given('I have a found item {string} with status {string}') do |item_name, status|
    @found_item = (@user || User.first).found_items.create!(
      item_type: 'phone',
      description: item_name,
      location: 'Butler Library',
      found_date: Date.today - 2.days,
      status: status
    )
  end
  
  Then('I should not see the {string} button') do |button_text|
    expect(page).not_to have_button(button_text)
  end
  
  
  # --------------------------------------------------
  # Public Feed
  # --------------------------------------------------
  Given('multiple users have posted found items') do
    @user1 = User.create!(email: 'ab1234@columbia.edu', password: 'password', uni: 'ab1234', first_name: "User", last_name: "First")
    @user2 = User.create!(email: 'bc5678@columbia.edu', password: 'password', uni: 'bc5678', first_name: "User2", last_name: "Second")
  
    @item1 = @user1.found_items.create!(
      item_type: 'phone',
      description: 'Black iPhone 14 found near Hamilton Hall',
      location: 'Hamilton Hall',
      found_date: Date.today,
      status: 'active'
    )
  
    @item2 = @user2.found_items.create!(
      item_type: 'laptop',
      description: 'Silver MacBook left in Butler Library',
      location: 'Butler Library',
      found_date: Date.today - 1.day,
      status: 'active'
    )
  end
  
  When('I visit the public found items feed page') do
    visit feed_found_items_path
  end
  
  Then('I should see found items from multiple users') do
    expect(page).to have_content('Black iPhone 14')
    expect(page).to have_content('Silver MacBook')
  end
  
  Then('I should see each found item’s description, location, date, and "Posted by" email') do
    expect(page).to have_content('Black iPhone 14')
    expect(page).to have_content('Hamilton Hall')
    expect(page).to have_content('ab1234@columbia.edu')
  
    expect(page).to have_content('Silver MacBook')
    expect(page).to have_content('Butler Library')
    expect(page).to have_content('bc5678@columbia.edu')
  end
  
  Then('I should not see the "Claim Item" button for my own items') do
    @user.found_items.each do |item|
      within(:xpath, "//div[contains(.,'#{item.description}')]") do
        expect(page).not_to have_button('Claim Item')
      end
    end
  end
  
  Then('I should see the "Claim Item" button for items posted by others') do
    FoundItem.where.not(user: @user).each do |item|
      within(:css, ".feed-card[data-desc='#{item.description}']") do
        expect(page).to have_link('Claim Item', href: new_found_item_claim_path(item))
      end
    end
  end
  
  
  # --------------------------------------------------
  # Claims (No Verification / With Verification)
  # --------------------------------------------------
  Given('another user has posted a found item {string}') do |desc|
    @poster = User.create!(email: 'po1111@columbia.edu', password: 'password', uni: 'po1122', first_name: "Another", last_name: "First", verified: true)
    @found_item = @poster.found_items.create!(
      item_type: 'laptop',
      description: desc,
      location: 'Uris Hall',
      found_date: Date.today,
      status: 'active'
    )
  end
  
  Given('another user has posted a found item {string} with verification questions') do |desc|
    @poster = User.create!(
      email: 'vv1111@columbia.edu',
      password: 'password',
      uni: 'vv1111',
      first_name: 'Verifier',
      last_name: 'User'
    )
  
    @found_item = @poster.found_items.create!(
      item_type: 'wallet',
      description: desc,
      location: 'Low Library',
      found_date: Date.today,
      status: 'active'
    )
  
    @found_item.verification_questions.create!(
      question: 'What color is the wallet?',
      option_a: 'Brown',
      option_b: 'Black',
      option_c: 'Blue',
      option_d: 'Red',
      correct_option: 'A'
    )
  end
  
  When('I click on "Claim Item" for {string}') do |item_name|
    within(:css, ".feed-card[data-desc='#{item_name}']") do
      click_link 'Claim Item'
    end
  end
  
  Then('I should be on the claim form page') do
    expect(page).to have_content('Claim "')
    expect(page).to have_selector('form#claim-form')
  end
  
  Then('I should see the verification questions displayed') do
    expect(page).to have_content('What color is the wallet?')
    expect(page).to have_content('A. Brown')
    expect(page).to have_content('B. Black')
    expect(page).to have_content('C. Blue')
    expect(page).to have_content('D. Red')
  end
  
  When('I answer the verification questions correctly') do
    choose('A') if page.has_field?('A', type: 'radio')
    fill_in 'Describe your lost item (required)', with: 'Brown leather wallet with initials on flap'
  end
  
  When('I choose incorrect answers for the verification questions') do
    choose('B. Black')
    fill_in 'Describe your lost item (required)', with: 'Brown leather wallet with initials on flap'
  end
  
  
  # --------------------------------------------------
  # Claim Review (Poster Actions)
  # --------------------------------------------------
  Then('I log in as the poster of the found item') do
    @poster.update!(verified: true) if @poster.respond_to?(:verified)
  
    visit dashboard_path rescue nil
    if page.has_button?('Logout', wait: 1)
      click_button 'Logout'
    elsif page.has_link?('Logout', wait: 1)
      click_link 'Logout'
    end
  
    visit login_path
    fill_in 'Email', with: @poster.email
    fill_in 'Password', with: 'password'
    click_button 'Log In'
  
    expect(page).to have_current_path(dashboard_path, ignore_query: true)
    expect(page).to have_content('Welcome back')
    expect(page).to have_content('Recent Lost Items')
  end
  
  When('I visit the match details page for the found item') do
    @match = Match.find_by(found_item: @found_item)
    visit match_path(@match)
  end
  
  Then('I should see their answers marked as correct or wrong') do
    expect(page).to have_content('Q1:')
    expect(page).to have_content('Answer:')
    expect(page).to have_css('.correct-answer, .wrong-answer')
  end
  
  Then('I should see the "Approve Claim" and "Reject Claim" buttons') do
    expect(page).to have_button('✅ Approve Claim')
    expect(page).to have_button('❌ Reject Claim')
  end
  
  Then('the match status should be {string}') do |expected_status|
    @match = Match.find_by(found_item: @found_item)
    expect(@match).not_to be_nil, "Expected a match to exist for #{@found_item.description}, but none was found."
    expect(@match.status).to eq(expected_status)
  end  