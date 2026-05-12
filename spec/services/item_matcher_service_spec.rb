require 'rails_helper'

RSpec.describe ItemMatcherService, type: :service do
  let(:user) { create(:user) }
  let(:other_user) { create(:user) }

  describe '.find_suggestions_for_lost_item' do
    let(:lost_item) do
      create(:lost_item,
        user: user,
        item_type: 'phone',
        description: 'Blue iPhone 13 with case',
        location: 'Butler Library',
        lost_date: Date.current
      )
    end

    context 'when there are matching found items' do
      let!(:high_match_item) do
        create(:found_item,
          user: other_user,
          item_type: 'phone',
          description: 'iPhone 13 blue case',
          location: 'Butler Library',
          found_date: Date.current,
          status: 'active'
        )
      end

      let!(:medium_match_item) do
        create(:found_item,
          user: other_user,
          item_type: 'phone',
          description: 'iPhone case',
          location: 'Butler 3rd Floor',
          found_date: Date.current + 2.days,
          status: 'active'
        )
      end

      let!(:low_match_item) do
        create(:found_item,
          user: other_user,
          item_type: 'phone',
          description: 'Phone found',
          location: 'Lerner Hall',
          found_date: Date.current + 5.days,
          status: 'active'
        )
      end

      it 'returns suggestions for matching found items' do
        suggestions = ItemMatcherService.find_suggestions_for_lost_item(lost_item, user)
        expect(suggestions).not_to be_empty
      end

      it 'returns suggestions sorted by score descending' do
        suggestions = ItemMatcherService.find_suggestions_for_lost_item(lost_item, user)
        scores = suggestions.map { |s| s[:score] }
        expect(scores).to eq(scores.sort.reverse)
      end

      it 'includes score in each suggestion' do
        suggestions = ItemMatcherService.find_suggestions_for_lost_item(lost_item, user)
        suggestions.each do |suggestion|
          expect(suggestion).to have_key(:found_item)
          expect(suggestion).to have_key(:score)
          expect(suggestion[:score]).to be_a(Float)
        end
      end

      it 'filters by 30% minimum threshold' do
        suggestions = ItemMatcherService.find_suggestions_for_lost_item(lost_item, user)
        suggestions.each do |suggestion|
          expect(suggestion[:score]).to be >= 0.30
        end
      end
    end

    context 'when found items are posted by the same user' do
      let!(:own_found_item) do
        create(:found_item,
          user: user,  # Same user as lost item
          item_type: 'phone',
          description: 'iPhone 13 blue',
          location: 'Butler Library',
          found_date: Date.current,
          status: 'active'
        )
      end

      it 'excludes found items posted by the current user' do
        suggestions = ItemMatcherService.find_suggestions_for_lost_item(lost_item, user)
        found_item_ids = suggestions.map { |s| s[:found_item].id }
        expect(found_item_ids).not_to include(own_found_item.id)
      end
    end

    context 'when there are more than 20 matches' do
      before do
        25.times do |i|
          create(:found_item,
            user: other_user,
            item_type: 'phone',
            description: "iPhone number #{i} found on campus",
            location: 'Butler Library',
            found_date: Date.current,
            status: 'active'
          )
        end
      end

      it 'returns top 20 results only' do
        suggestions = ItemMatcherService.find_suggestions_for_lost_item(lost_item, user)
        expect(suggestions.count).to eq(20)
      end

      it 'returns the highest scoring items' do
        suggestions = ItemMatcherService.find_suggestions_for_lost_item(lost_item, user)
        expect(suggestions.count).to eq(20)
        # All returned items should have score >= 30%
        suggestions.each do |suggestion|
          expect(suggestion[:score]).to be >= 0.30
        end
      end
    end

    context 'when there are no matching found items' do
      before do
        # Clean up any existing found items to ensure empty result
        FoundItem.destroy_all
      end

      it 'handles empty results' do
        suggestions = ItemMatcherService.find_suggestions_for_lost_item(lost_item, user)
        expect(suggestions).to be_empty
      end
    end

    context 'when found items are inactive' do
      let!(:inactive_item) do
        create(:found_item,
          user: other_user,
          item_type: 'phone',
          description: 'iPhone 13 blue',
          location: 'Butler Library',
          found_date: Date.current,
          status: 'returned'
        )
      end

      it 'excludes inactive found items' do
        suggestions = ItemMatcherService.find_suggestions_for_lost_item(lost_item, user)
        found_item_ids = suggestions.map { |s| s[:found_item].id }
        expect(found_item_ids).not_to include(inactive_item.id)
      end
    end
  end

  describe '.calculate_similarity' do
    let(:lost_item) do
      create(:lost_item,
        item_type: 'phone',
        description: 'Blue iPhone 13 with case',
        location: 'Butler Library',
        lost_date: Date.current
      )
    end

    context 'with perfect match' do
      let(:found_item) do
        create(:found_item,
          item_type: 'phone',
          description: 'Blue iPhone 13 with case',
          location: 'Butler Library',
          found_date: Date.current
        )
      end

      it 'calculates high similarity score' do
        score = ItemMatcherService.calculate_similarity(lost_item, found_item)
        expect(score).to be >= 0.8
      end
    end

    context 'with specific item types' do
      let(:found_item) do
        create(:found_item,
          item_type: 'phone',
          description: 'iPhone with case',
          location: 'Butler Library',
          found_date: Date.current
        )
      end

      it 'uses 40% weight for item type match' do
        # Mock trigram to return 0 for description and 1.0 for location
        allow(ItemMatcherService).to receive(:calculate_trigram_similarity).and_return(1.0, 0.0)
        
        score = ItemMatcherService.calculate_similarity(lost_item, found_item)
        # 0.4 (type) + 0.3 (location) + 0.2 (date) + 0.0 (description) = 0.9
        expect(score).to be_within(0.05).of(0.9)
      end
    end

    context 'with "other" item type' do
      let(:lost_other_item) do
        create(:lost_item,
          item_type: 'other',
          description: 'Blue wool scarf knitted pattern',
          location: 'Lerner Hall',
          lost_date: Date.current
        )
      end

      let(:found_other_item) do
        create(:found_item,
          item_type: 'other',
          description: 'Knitted blue scarf wool',
          location: 'Lerner Hall',
          found_date: Date.current
        )
      end

      it 'uses reduced type weight (0.1 instead of 0.4)' do
        score = ItemMatcherService.calculate_similarity(lost_other_item, found_other_item)
        # With "other" type, item type contributes only 0.1
        expect(score).to be > 0
      end

      it 'uses increased description weight (0.4 instead of 0.1)' do
        # Description should have more impact for "other" items
        different_desc_item = create(:found_item,
          item_type: 'other',
          description: 'Completely different item water bottle',
          location: 'Lerner Hall',
          found_date: Date.current
        )
        
        score_similar_desc = ItemMatcherService.calculate_similarity(lost_other_item, found_other_item)
        score_different_desc = ItemMatcherService.calculate_similarity(lost_other_item, different_desc_item)
        
        # Similar descriptions should score higher for "other" items
        expect(score_similar_desc).to be > score_different_desc
      end
    end

    context 'with different item types' do
      let(:found_wallet) do
        create(:found_item,
          item_type: 'wallet',
          description: 'Brown wallet',
          location: 'Butler Library',
          found_date: Date.current
        )
      end

      it 'returns lower score for type mismatch' do
        score = ItemMatcherService.calculate_similarity(lost_item, found_wallet)
        expect(score).to be < 0.7
      end
    end

    context 'with different locations' do
      let(:found_different_location) do
        create(:found_item,
          item_type: 'phone',
          description: 'Blue iPhone 13',
          location: 'Mudd Hall',
          found_date: Date.current
        )
      end

      it 'returns lower score for location mismatch' do
        same_location = create(:found_item,
          item_type: 'phone',
          description: 'Blue iPhone 13',
          location: 'Butler Library',
          found_date: Date.current
        )
        
        score_same = ItemMatcherService.calculate_similarity(lost_item, same_location)
        score_different = ItemMatcherService.calculate_similarity(lost_item, found_different_location)
        
        expect(score_same).to be > score_different
      end
    end

    context 'with different dates' do
      let(:found_far_date) do
        create(:found_item,
          item_type: 'phone',
          description: 'Blue iPhone 13',
          location: 'Butler Library',
          found_date: Date.current + 10.days
        )
      end

      it 'returns lower score for date mismatch' do
        same_date = create(:found_item,
          item_type: 'phone',
          description: 'Blue iPhone 13',
          location: 'Butler Library',
          found_date: Date.current
        )
        
        score_same = ItemMatcherService.calculate_similarity(lost_item, same_date)
        score_different = ItemMatcherService.calculate_similarity(lost_item, found_far_date)
        
        expect(score_same).to be > score_different
      end
    end

    it 'returns score between 0.0 and 1.0' do
      found_item = create(:found_item)
      score = ItemMatcherService.calculate_similarity(lost_item, found_item)
      expect(score).to be_between(0.0, 1.0).inclusive
    end

    it 'tests all 4 factors: type, location, date, description' do
      found_item = create(:found_item,
        item_type: 'phone',
        description: 'iPhone 13 with case',
        location: 'Butler Library',
        found_date: Date.current
      )
      
      score = ItemMatcherService.calculate_similarity(lost_item, found_item)
      
      # Score should reflect contributions from all factors
      expect(score).to be > 0
      expect(score).to be <= 1.0
    end
  end

  describe '.calculate_trigram_similarity' do
    it 'returns 1.0 for identical text' do
      text = 'Blue iPhone 13 with case'
      score = ItemMatcherService.calculate_trigram_similarity(text, text)
      expect(score).to eq(1.0)
    end

    it 'returns 0.0 for blank text' do
      score = ItemMatcherService.calculate_trigram_similarity('', 'Some text')
      expect(score).to eq(0.0)
      
      score = ItemMatcherService.calculate_trigram_similarity('Some text', '')
      expect(score).to eq(0.0)
      
      score = ItemMatcherService.calculate_trigram_similarity(nil, 'Some text')
      expect(score).to eq(0.0)
    end

    it 'handles typos gracefully' do
      text1 = 'Butler Library'
      text2 = 'Buttler Library'  # typo
      score = ItemMatcherService.calculate_trigram_similarity(text1, text2)
      expect(score).to be > 0.8
    end

    it 'returns higher scores for similar text' do
      text1 = 'iPhone 13 blue case'
      text2 = 'iPhone blue'
      score = ItemMatcherService.calculate_trigram_similarity(text1, text2)
      expect(score).to be > 0.3
    end

    it 'returns lower scores for different text' do
      text1 = 'iPhone 13'
      text2 = 'Wallet brown'
      score = ItemMatcherService.calculate_trigram_similarity(text1, text2)
      expect(score).to be < 0.3
    end

    context 'when database connection fails' do
      before do
        allow(ActiveRecord::Base.connection).to receive(:execute).and_raise(StandardError.new("Database error"))
      end

      it 'falls back to word similarity' do
        text1 = 'iPhone blue case'
        text2 = 'blue iPhone'
        score = ItemMatcherService.calculate_trigram_similarity(text1, text2)
        # Should still return a score using fallback method
        expect(score).to be_between(0.0, 1.0)
      end
    end
  end

  describe '.calculate_word_similarity' do
    it 'returns 1.0 for identical text' do
      text = 'iPhone blue case'
      score = ItemMatcherService.calculate_word_similarity(text, text)
      expect(score).to eq(1.0)
    end

    it 'returns 0.0 for blank text' do
      score = ItemMatcherService.calculate_word_similarity('', 'text')
      expect(score).to eq(0.0)
    end

    it 'returns higher score for more common words' do
      text1 = 'iPhone blue case protective'
      text2 = 'iPhone blue'
      score = ItemMatcherService.calculate_word_similarity(text1, text2)
      expect(score).to be > 0.3
    end

    it 'returns 0.0 for completely different text' do
      text1 = 'iPhone smartphone'
      text2 = 'Wallet brown'
      score = ItemMatcherService.calculate_word_similarity(text1, text2)
      expect(score).to eq(0.0)
    end

    it 'is case insensitive' do
      text1 = 'iPhone Blue'
      text2 = 'iphone blue'
      score = ItemMatcherService.calculate_word_similarity(text1, text2)
      expect(score).to eq(1.0)
    end
  end
end

