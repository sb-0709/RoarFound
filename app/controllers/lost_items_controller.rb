class LostItemsController < ApplicationController
  before_action :require_login
  before_action :set_lost_item, only: [:show, :mark_found, :close, :suggestions]
  
  def index
    if current_user
      # Show only the logged-in user's lost items
      @lost_items = current_user.lost_items.includes(:matches).order(lost_date: :desc)
      @lost_items = @lost_items.by_type(params[:item_type]) if params[:item_type].present?
      @lost_items = @lost_items.by_location(params[:location]) if params[:location].present?
    else
      # Redirect to login if no user is logged in
      flash[:alert] = "Please log in to view your lost items."
      redirect_to login_path
    end
  end

  def all
    # Show all lost items from all users
    @viewing_all = true
    @lost_items = LostItem.includes(:user, :matches).order(lost_date: :desc)
    @lost_items = @lost_items.by_type(params[:item_type]) if params[:item_type].present?
    @lost_items = @lost_items.by_location(params[:location]) if params[:location].present?
    render :index
  end

  def show
    @matches = @lost_item.matches.includes(:found_item).order(similarity_score: :desc)
  end

  def new
    @lost_item = current_user.lost_items.build
  end

  def create
    @lost_item = current_user.lost_items.build(lost_item_params)
    
    if @lost_item.save
      redirect_to @lost_item, notice: 'Lost item posted successfully!'
    else
      render :new
    end
  end

  def mark_found
    unless @lost_item.user == current_user
      flash[:alert] = "You can only mark your own items as found."
      redirect_to @lost_item
      return
    end
    
    @lost_item.mark_as_found!
    redirect_to @lost_item, notice: 'Item marked as found!'
  end

  def close
    unless @lost_item.user == current_user
      flash[:alert] = "You can only close your own lost item posts."
      redirect_to @lost_item
      return
    end
    
    @lost_item.close!
    redirect_to @lost_item, notice: 'Lost item post closed!'
  end

  def feed
  @lost_items = LostItem.active.includes(:user)
    # Filtering: item_type, location, start_date, end_date
    @lost_items = @lost_items.by_type(params[:item_type]) if params[:item_type].present?
    @lost_items = @lost_items.by_location(params[:location]) if params[:location].present?
    if params[:start_date].present?
      begin
        sd = Date.parse(params[:start_date])
        @lost_items = @lost_items.where('lost_date >= ?', sd)
      rescue ArgumentError
        # ignore invalid date
      end
    end
    # Sorting by lost_date; default to newest first
    case params[:sort]
    when 'date_asc'
      @lost_items = @lost_items.order(lost_date: :asc)
    else
      @lost_items = @lost_items.order(lost_date: :desc)
    end
    if params[:end_date].present?
      begin
        ed = Date.parse(params[:end_date])
        @lost_items = @lost_items.where('lost_date <= ?', ed)
      rescue ArgumentError
        # ignore invalid date
      end
    end
    visible_statuses = %w[pending claimed approved rejected]

    # incoming requests for found items the current_user posted
    @incoming_requests = Match
      .includes(:found_item, :claimer, :lost_item)
      .joins(:found_item)
      .where('found_items.user_id = ?', current_user.id)
      .where.not(claimer_id: nil)
      .where(status: visible_statuses)
      .order(created_at: :desc)
  end

  def suggestions
    # Verify that the current user owns this lost item
    unless @lost_item.user == current_user
      flash[:alert] = "You can only view suggestions for your own lost items."
      redirect_to @lost_item
      return
    end

    # Get suggestions using the ItemMatcherService
    @suggestions = ItemMatcherService.find_suggestions_for_lost_item(@lost_item, current_user)
  end

  private

  def set_lost_item
    @lost_item = LostItem.find(params[:id])
  end

  def lost_item_params
    params.require(:lost_item).permit(
      :item_type, :description, :location, :lost_date, :status, photos: []
    )
  end
end
