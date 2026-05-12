class DashboardController < ApplicationController
  before_action :require_login
  
  def index
    @user = current_user
    @lost_items = @user.lost_items.active.recent.limit(5)
    @found_items = @user.found_items.active.recent.limit(5)
    
    # pending requests created by users (status = 'pending')
    @pending_requests_for_claimer = Match
      .where(claimer_id: @user.id, status: 'pending')
      .includes(:found_item, :lost_item)
      .order(created_at: :desc)
      .limit(10)

    @pending_requests_for_founder = Match
      .joins(:found_item)
      .where(found_items: { user_id: @user.id }, status: 'pending')
      .where.not(claimer_id: nil)
      .includes(:claimer, :lost_item, :found_item)
      .order(created_at: :desc)
      .limit(10)

    # counts for badges / stats
    @claimer_pending_count = Match.where(claimer_id: @user.id, status: 'pending').count
    @founder_pending_count  = Match.joins(:found_item)
                                   .where(found_items: { user_id: @user.id }, status: 'pending')
                                   .where.not(claimer_id: nil)
                                   .count
    # decide which list to show in the "Pending Matches" section:
    # - show incoming requests to a founder if they exist
    # - otherwise show the claimer's pending claims
    @pending_matches = if @pending_requests_for_founder.any?
                         @pending_requests_for_founder
                       else
                         @pending_requests_for_claimer
                       end
   
    @recent_activity = get_recent_activity
    
    # Load recent unread notifications
    @recent_notifications = @user.notifications.unread.order(created_at: :desc).limit(5)
  end

  private

  def get_recent_activity
    activities = []
    
    # Add recent lost items
    @user.lost_items.recent.each do |item|
      activities << {
        type: 'lost_item',
        item: item,
        date: item.created_at,
        description: "Posted lost #{item.item_type}"
      }
    end
    
    # Add recent found items
    @user.found_items.recent.each do |item|
      activities << {
        type: 'found_item',
        item: item,
        date: item.created_at,
        description: "Posted found #{item.item_type}"
      }
    end
    
    # Add recent matches
    Match.joins(:lost_item, :found_item)
         .where('lost_items.user_id = ? OR found_items.user_id = ?', @user.id, @user.id)
         .where('matches.created_at >= ?', 30.days.ago).each do |match|
      activities << {
        type: 'match',
        item: match,
        date: match.created_at,
        description: "New match found (#{(match.similarity_score * 100).round}% similarity)"
      }
    end
    
    activities.sort_by { |a| a[:date] }.reverse.first(10)
  end
end
