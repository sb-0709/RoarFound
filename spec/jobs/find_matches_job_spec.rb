require 'rails_helper'

RSpec.describe FindMatchesJob, type: :job do
  let(:user) { create(:user) }
  let(:other_user) { create(:user) }
  
  describe '#perform' do
    context 'with a LostItem' do
      let(:lost_item) { create(:lost_item, user: user, item_type: 'phone', location: 'Butler Library', lost_date: Date.current) }

      it 'calls find_matches_for_lost_item' do
        job = FindMatchesJob.new
        allow(job).to receive(:find_matches_for_lost_item)
        job.perform(lost_item.id, 'LostItem')
        expect(job).to have_received(:find_matches_for_lost_item).with(lost_item)
      end

      it 'finds potential matches' do
        found_item = create(:found_item, 
          item_type: 'phone', 
          location: 'Butler Library', 
          found_date: Date.current,
          status: 'active'
        )
        
        FindMatchesJob.new.perform(lost_item.id, 'LostItem')
        
        expect(Match.count).to be > 0
      end

      it 'creates matches with similarity score >= 0.5' do
        found_item = create(:found_item, 
          item_type: 'phone', 
          location: 'Butler Library', 
          found_date: Date.current,
          status: 'active'
        )
        
        FindMatchesJob.new.perform(lost_item.id, 'LostItem')
        
        match = Match.last
        expect(match.similarity_score).to be >= 0.5
      end

      it 'uses ItemMatcherService to calculate similarity' do
        found_item = create(:found_item, 
          item_type: 'phone', 
          location: 'Butler Library', 
          found_date: Date.current,
          status: 'active'
        )
        
        # Clean up any other found items to avoid interference
        FoundItem.where.not(id: found_item.id).destroy_all
        
        expect(ItemMatcherService).to receive(:calculate_similarity)
          .with(lost_item, found_item)
          .and_call_original
        
        FindMatchesJob.new.perform(lost_item.id, 'LostItem')
      end

      it 'prevents duplicate matches' do
        found_item = create(:found_item, 
          item_type: 'phone', 
          location: 'Butler Library', 
          found_date: Date.current,
          status: 'active'
        )
        
        # Run job twice
        job = FindMatchesJob.new
        job.perform(lost_item.id, 'LostItem')
        job.perform(lost_item.id, 'LostItem')
        
        # Should only create one match
        matches = Match.where(lost_item: lost_item, found_item: found_item)
        expect(matches.count).to eq(1)
      end

      it 'only creates matches above 0.5 threshold' do
        # Create a found item that won't match well
        found_item = create(:found_item, 
          item_type: 'wallet',  # Different type
          location: 'Mudd Hall',  # Different location
          found_date: Date.current + 20.days,  # Far date
          status: 'active'
        )
        
        FindMatchesJob.new.perform(lost_item.id, 'LostItem')
        
        # Should not create a match
        match = Match.find_by(lost_item: lost_item, found_item: found_item)
        expect(match).to be_nil
      end
    end

    context 'with a FoundItem' do
      let(:found_item) { create(:found_item, user: user, item_type: 'phone', location: 'Butler Library', found_date: Date.current) }

      it 'calls find_matches_for_found_item' do
        job = FindMatchesJob.new
        allow(job).to receive(:find_matches_for_found_item)
        job.perform(found_item.id, 'FoundItem')
        expect(job).to have_received(:find_matches_for_found_item).with(found_item)
      end

      it 'finds potential matches' do
        lost_item = create(:lost_item, 
          item_type: 'phone', 
          location: 'Butler Library', 
          lost_date: Date.current,
          status: 'active'
        )
        
        FindMatchesJob.new.perform(found_item.id, 'FoundItem')
        
        expect(Match.count).to be > 0
      end

      it 'uses ItemMatcherService to calculate similarity' do
        lost_item = create(:lost_item, 
          item_type: 'phone', 
          location: 'Butler Library', 
          lost_date: Date.current,
          status: 'active'
        )
        
        expect(ItemMatcherService).to receive(:calculate_similarity)
          .with(lost_item, found_item)
          .and_call_original
        
        FindMatchesJob.new.perform(found_item.id, 'FoundItem')
      end

      it 'prevents duplicate matches' do
        lost_item = create(:lost_item, 
          item_type: 'phone', 
          location: 'Butler Library', 
          lost_date: Date.current,
          status: 'active'
        )
        
        # Run job twice
        job = FindMatchesJob.new
        job.perform(found_item.id, 'FoundItem')
        job.perform(found_item.id, 'FoundItem')
        
        # Should only create one match
        matches = Match.where(lost_item: lost_item, found_item: found_item)
        expect(matches.count).to eq(1)
      end
    end
  end
end
