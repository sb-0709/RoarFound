class FindMatchesJob < ApplicationJob
  queue_as :default

  def perform(item_id, item_type)
    case item_type
    when "LostItem"
      lost_item = LostItem.find(item_id)
      find_matches_for_lost_item(lost_item)
    when "FoundItem"
      found_item = FoundItem.find(item_id)
      find_matches_for_found_item(found_item)
    end
  end

  private

  def find_matches_for_lost_item(lost_item)
    # Find potential matches based on item type, location, and date proximity
    potential_found_items = FoundItem.active
                                   .by_type(lost_item.item_type)
                                   .where('found_date >= ? AND found_date <= ?', 
                                          lost_item.lost_date - 7.days, 
                                          lost_item.lost_date + 7.days)
                                   .limit(5)

    potential_found_items.each do |found_item|
      # Use ItemMatcherService for consistent similarity calculation
      similarity_score = ItemMatcherService.calculate_similarity(lost_item, found_item)
      
      if similarity_score >= 0.5 # Minimum threshold for creating a match
        # Avoid creating duplicate matches
        existing_match = Match.find_by(lost_item: lost_item, found_item: found_item)
        next if existing_match.present?
        
        match = Match.create!(
          lost_item: lost_item,
          found_item: found_item,
          similarity_score: similarity_score,
          status: 'pending'
        )
        
        # Create in-app notification for the user who lost the item
        similarity_percentage = (similarity_score * 100).round
        msg = "Potential match found for your lost #{lost_item.item_type}! Similarity: #{similarity_percentage}%"
        Notification.create!(
          user: lost_item.user,
          action: 'match_found',
          notifiable: match,
          message: msg
        )
      end
    end
  end

  def find_matches_for_found_item(found_item)
    # Find potential matches based on item type, location, and date proximity
    potential_lost_items = LostItem.active
                                  .by_type(found_item.item_type)
                                  .where('lost_date >= ? AND lost_date <= ?', 
                                         found_item.found_date - 7.days, 
                                         found_item.found_date + 7.days)
                                  .limit(5)

    potential_lost_items.each do |lost_item|
      # Use ItemMatcherService for consistent similarity calculation
      similarity_score = ItemMatcherService.calculate_similarity(lost_item, found_item)
      
      if similarity_score >= 0.5 # Minimum threshold for creating a match
        # Avoid creating duplicate matches
        existing_match = Match.find_by(lost_item: lost_item, found_item: found_item)
        next if existing_match.present?
        
        match = Match.create!(
          lost_item: lost_item,
          found_item: found_item,
          similarity_score: similarity_score,
          status: 'pending'
        )
        
        # Create in-app notification for the user who lost the item
        similarity_percentage = (similarity_score * 100).round
        msg = "Potential match found for your lost #{lost_item.item_type}! Similarity: #{similarity_percentage}%"
        Notification.create!(
          user: lost_item.user,
          action: 'match_found',
          notifiable: match,
          message: msg
        )
      end
    end
  end
end
