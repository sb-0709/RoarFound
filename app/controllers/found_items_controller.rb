class FoundItemsController < ApplicationController
  before_action :require_login, except: [:index]

  def new
    @found_item = FoundItem.new(found_date: Date.today)
  end

  def create
    @found_item = current_user.found_items.new(found_item_params)

    if @found_item.save
      # redirect_to @found_item, notice: "Your found item has been posted."
      redirect_to new_found_item_verification_question_path(@found_item)
    else
      flash.now[:alert] = "Please fix the errors below."
      render :new, status: :unprocessable_entity
    end
  end

  def index
    # only show the logged-in user's found items for now
    @found_items = current_user.found_items.order(found_date: :desc)
  end   

  def show
    @found_item = FoundItem.find(params[:id])
  end

  def mark_returned
    @found_item = FoundItem.find(params[:id])

    if @found_item.user == current_user
      @found_item.mark_as_returned!
      flash[:notice] = "🎉 Item marked as returned! Reputation +5."
    else
      flash[:alert] = "Could not mark as returned."
    end

    redirect_to @found_item
  end

  def close
    @found_item = FoundItem.find(params[:id])
  
    if @found_item.user == current_user
      @found_item.close!
      flash[:notice] = "📦 Listing closed successfully."
    else
      flash[:alert] = "Could not close this listing."
    end
  
    redirect_to @found_item
  end

  def feed
  @found_items = FoundItem.active.includes(:user)
    # Filtering: item_type, location, start_date, end_date
    @found_items = @found_items.by_type(params[:item_type]) if params[:item_type].present?
    @found_items = @found_items.by_location(params[:location]) if params[:location].present?
    if params[:start_date].present?
      begin
        sd = Date.parse(params[:start_date])
        @found_items = @found_items.where('found_date >= ?', sd)
      rescue ArgumentError
      end
    end
    if params[:end_date].present?
      begin
        ed = Date.parse(params[:end_date])
        @found_items = @found_items.where('found_date <= ?', ed)
      rescue ArgumentError
      end
    end
    # Sorting by found_date; default to newest first
    case params[:sort]
    when 'date_asc'
      @found_items = @found_items.order(found_date: :asc)
    else
      @found_items = @found_items.order(found_date: :desc)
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

  def claim
    @found_item = FoundItem.find(params[:id])
  
    if @found_item.user != current_user && @found_item.status == 'active'
      match = Match.create!(
        lost_item: nil,
        found_item: @found_item,
        claimer: current_user,
        similarity_score: 1.0,
        status: 'pending'
      )
      flash[:notice] = "✅ Claim request sent to the poster!"
    else
      flash[:alert] = "You cannot claim this item."
    end
  
    redirect_to feed_found_items_path
  end  
  

  private

  def found_item_params
    params.require(:found_item).permit(
      :item_type, :description, :location, :found_date, :status, photos: []
    )
  end  
end
