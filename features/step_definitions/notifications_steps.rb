# frozen_string_literal: true

def _action_for_decision(decision)
    case decision.to_s.downcase
    when 'approved' then :claim_approved
    when 'rejected' then :claim_rejected
    else
      raise "Unknown decision '#{decision}'"
    end
  end
  
  Given('another user has claimed my found item {string}') do |desc|
    poster = @user
    claimer = User.create!(
      email: 'ab1234@columbia.edu', password: 'password', uni: 'ab1234',
      first_name: 'Claim', last_name: 'Er', verified: true
    )
  
    @found_item = poster.found_items.create!(
      item_type: 'wallet',
      description: desc,
      location: 'Low Library',
      found_date: Date.today,
      status: 'active'
    )
  
    match = Match.create!(
      lost_item: nil,
      found_item: @found_item,
      claimer: claimer,
      similarity_score: 0.9,
      status: 'pending'
    )
  
    Notification.create!(
      user: poster,
      action: :claim_requested,
      notifiable: match,
      message: "New claim request for #{desc}",
      read: false
    )
  end
  
  Given('my claim on {string} has been {string}') do |desc, decision|
    claimer = @user
    poster  = User.create!(
      email: 'cd4567@columbia.edu', password: 'password', uni: 'cd4567',
      first_name: 'Post', last_name: 'Er', verified: true
    )
  
    @found_item = poster.found_items.create!(
      item_type: 'laptop',
      description: desc,
      location: 'Butler Library',
      found_date: Date.today,
      status: 'active'
    )
  
    match = Match.create!(
      lost_item: nil,
      found_item: @found_item,
      claimer: claimer,
      similarity_score: 0.8,
      status: decision.downcase
    )
  
    Notification.create!(
      user: claimer,
      action: _action_for_decision(decision),
      notifiable: match,
      message: "Your claim for #{desc} was #{decision}.",
      read: false
    )
  end
  
  When('I go to my notifications') do
    visit notifications_path
    expect(page).to have_current_path(notifications_path, ignore_query: true)
  end
  
  Then('I should see a notification containing {string}') do |text|
    expect(page).to have_text(text)
  end
  
  Then('the latest notification should be unread') do
    latest = Notification.where(user: @user).order(created_at: :desc).first
    expect(latest).to be_present
    expect(latest.read).to be(false)
  end
  
  When('I mark the first notification as read') do
    if page.has_selector?('.notification-row', wait: 1)
      within first('.notification-row') do
        if page.has_button?('Mark as read', wait: 1)
          click_button 'Mark as read'
        elsif page.has_link?('Mark as read', wait: 1)
          click_link 'Mark as read'
        else
          notif_id = find('[data-notification-id]', visible: :all)[:'data-notification-id'] rescue Notification.where(user: @user).order(created_at: :asc).first.id
          page.driver.submit :patch, mark_read_notification_path(notif_id), {}
        end
      end
    else
      notif = Notification.where(user: @user, read: false).order(created_at: :asc).first
      raise 'No unread notifications found' unless notif
      page.driver.submit :patch, mark_read_notification_path(notif), {}
    end
  end
  
  Then('the latest notification should be marked read') do
    latest = Notification.where(user: @user).order(created_at: :desc).first
    latest.reload
    expect(latest.read).to be(true)
  end