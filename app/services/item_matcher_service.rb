class ItemMatcherService
  # Find suggestions for a lost item, returning up to 20 matches with minimum 30% similarity
  def self.find_suggestions_for_lost_item(lost_item, current_user)
    # Get all active found items excluding those posted by the current user
    potential_found_items = FoundItem.active
                                     .where.not(user_id: current_user.id)
                                     .includes(:user)
    
    # Calculate similarity scores for each potential match
    suggestions = []
    potential_found_items.each do |found_item|
      score = calculate_similarity(lost_item, found_item)
      
      # Only include matches with at least 30% similarity
      if score >= 0.30
        suggestions << { found_item: found_item, score: score }
      end
    end
    
    # Sort by score descending and return top 20
    suggestions.sort_by { |s| -s[:score] }.first(20)
  end

  # Calculate similarity score between a lost item and found item
  def self.calculate_similarity(lost_item, found_item)
    score = 0.0
    
    # Determine if both items are "other" type for dynamic weighting
    both_other = (lost_item.item_type == 'other' && found_item.item_type == 'other')
    
    # Factor 1: Item Type Match (40% for specific types, 10% for "other")
    if lost_item.item_type == found_item.item_type
      score += both_other ? 0.1 : 0.4
    end
    
    # Factor 2: Location Proximity using trigram similarity (30%)
    location_similarity = calculate_trigram_similarity(lost_item.location, found_item.location)
    score += location_similarity * 0.3
    
    # Factor 3: Date Proximity (20%)
    days_diff = (lost_item.lost_date.to_date - found_item.found_date.to_date).abs
    if days_diff <= 1
      score += 0.2
    elsif days_diff <= 3
      score += 0.15
    elsif days_diff <= 7
      score += 0.1
    end
    
    # Factor 4: Description Similarity using trigram similarity (10% for specific, 40% for "other")
    description_similarity = calculate_trigram_similarity(lost_item.description, found_item.description)
    description_weight = both_other ? 0.4 : 0.1
    score += description_similarity * description_weight
    
    # Ensure score is between 0.0 and 1.0
    [[score, 0.0].max, 1.0].min
  end

  # Calculate trigram similarity between two texts using PostgreSQL pg_trgm extension
  def self.calculate_trigram_similarity(text1, text2)
    return 1.0 if text1 == text2
    return 0.0 if text1.blank? || text2.blank?
    
    # Use PostgreSQL's similarity function from pg_trgm extension
    result = ActiveRecord::Base.connection.execute(
      sanitize_sql([
        "SELECT similarity(?, ?) as score",
        text1.to_s,
        text2.to_s
      ])
    )
    
    result.first['score'].to_f
  rescue => e
    # Fallback to basic word matching if trigram similarity fails
    Rails.logger.warn "Trigram similarity failed: #{e.message}. Falling back to word matching."
    calculate_word_similarity(text1, text2)
  end

  # Fallback method: Calculate similarity using common words (used if trigram fails)
  def self.calculate_word_similarity(text1, text2)
    return 1.0 if text1 == text2
    return 0.0 if text1.blank? || text2.blank?
    
    words1 = text1.downcase.split
    words2 = text2.downcase.split
    common_words = words1 & words2
    total_words = (words1 + words2).uniq.length
    
    total_words > 0 ? common_words.length.to_f / total_words : 0.0
  end

  # Helper method to sanitize SQL
  def self.sanitize_sql(array)
    ActiveRecord::Base.sanitize_sql_array(array)
  end
end

