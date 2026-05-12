class MatchesController < ApplicationController
  before_action :require_login
  before_action :set_match, only: [:show, :claim, :approve, :reject]

  # All matches related to the current user (as finder or loser)
  def index
    # Show matches where current_user is the claimer OR the poster (owner of found_item)
    @matches = Match
            .includes(:found_item, :lost_item, :claimer)
            .left_joins(:found_item)
            .where('matches.claimer_id = :uid OR found_items.user_id = :uid', uid: current_user.id)
            .distinct
            .order(created_at: :desc)

    # Claims the current user made (claimer side)
    @claimer_matches = @matches
                        .where(claimer_id: current_user.id)
                        .where(status: ['pending', 'claimed', 'approved', 'rejected'])

    # Requests received by the current user (founder side)
    # IMPORTANT: only include records where a claimer exists and the status reflects a real request
    @founder_matches = @matches
                      .where('found_items.user_id = ?', current_user.id)
                      .where.not(claimer_id: nil)
                      .where(status: ['pending', 'claimed', 'approved', 'rejected'])

    # load notifications safely
    if ActiveRecord::Base.connection.data_source_exists?('notifications') && current_user.respond_to?(:notifications)
      @notifications = current_user.notifications.unread.order(created_at: :desc)
    else
      @notifications = []
    end
  end

  # Single match detail view
  def show
  end

   # POST /matches/:id/claim
  def claim
    if @match.claimer.present?
      flash[:alert] = "This match is already claimed."
    elsif @match.found_item&.user == current_user
      flash[:alert] = "You cannot claim your own found item."
    else
      @match.update!(claimer: current_user, status: 'pending')
      flash[:notice] = "Claim submitted."
    end

    # show list so "Claims you made" immediately includes this record
    redirect_to matches_path
  end

  # Only the poster of the found item can approve
  def approve
    unless @match.found_item&.user == current_user
      redirect_to matches_path, alert: "Not authorized." and return
    end

    ActiveRecord::Base.transaction do
      @match.update!(status: 'approved')

      # mark the found_item as found (safe helper or fallback)
      if @match.found_item.present?
        if @match.found_item.respond_to?(:mark_as_found!)
          @match.found_item.mark_as_found!
        else
          @match.found_item.update_column(:status, 'found') rescue nil
        end
        @match.found_item.reload rescue nil
      end

      # If this match references a lost_item, mark it found.
      # If not, try to find another match for same found_item that does reference a lost_item
      lost = @match.lost_item
      if lost.blank? && @match.found_item_id.present?
        other = Match.where(found_item_id: @match.found_item_id).where.not(lost_item_id: nil).order(created_at: :asc).first
        lost = other&.lost_item
      end

      if lost.present?
        if lost.respond_to?(:mark_as_found!)
          lost.mark_as_found!
        else
          lost.update_column(:status, 'found') rescue nil
        end
        lost.reload rescue nil
      else
        Rails.logger.info "Approve: no lost_item available to mark found for match #{@match.id}"
      end

      # cancel other pending/claimed/matched matches for the same found_item
      Match.where(found_item_id: @match.found_item_id)
           .where.not(id: @match.id)
           .where(status: %w[pending claimed matched])
           .update_all(status: 'cancelled', updated_at: Time.current)
    end

    redirect_to matches_path
  end

  # Only the poster of the found item can reject
  def reject
    if @match.found_item&.user == current_user
      @match.update!(status: 'rejected')
      flash[:alert] = "❌ Match rejected."
    else
      flash[:alert] = "You cannot reject this match."
    end
    redirect_to matches_path
  end

  private

  def set_match
    @match = Match.find(params[:id])
  end
end
