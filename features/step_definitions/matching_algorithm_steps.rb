# frozen_string_literal: true

Given('another user has posted an active found item {string} of type {string} at {string} on {string}') do |desc, item_type, location, date|
    @poster_for_match ||= User.create!(
      email: 'ab1234@columbia.edu',
      password: 'password',
      uni: 'ab1234',
      first_name: 'Match',
      last_name: 'Poster',
      verified: true
    )
  
    @found_item_for_match = @poster_for_match.found_items.create!(
      item_type:  item_type,
      description: desc,
      location:   location,
      found_date: Date.parse(date),
      status:     'active'
    )
  end
  
  Given('I have recorded a lost item {string} of type {string} at {string} on {string}') do |desc, item_type, location, date|
    @lost_item_for_match = @user.lost_items.create!(
      item_type:  item_type,
      description: desc,
      location:   location,
      lost_date:  Date.parse(date),
      status:     'active'
    )
  end
  
  When('background matching runs for that lost item') do
    FindMatchesJob.perform_now(@lost_item_for_match.id, 'LostItem')
  end
  
  When('background matching runs for that found item') do
    FindMatchesJob.perform_now(@found_item_for_match.id, 'FoundItem')
  end
  
  Then('a pending match should exist between my lost item and that found item') do
    @match_for_background = Match.find_by(
      lost_item:  @lost_item_for_match,
      found_item: @found_item_for_match
    )
  
    expect(@match_for_background).not_to be_nil
    expect(@match_for_background.status).to eq('pending')
    expect(@match_for_background.similarity_score).to be >= 0.5
  end
  
  Then('I should have a {string} notification about my lost item') do |action|
    notification = Notification.find_by(
      user:      @user,
      action:    action,
      notifiable: @match_for_background
    )
  
    expect(notification).not_to be_nil
    expect(notification.message).to include(@lost_item_for_match.item_type)
  end  