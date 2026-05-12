require 'rails_helper'

RSpec.describe LostItemsController, type: :controller do
  let(:user) { create(:user) }
  before { session[:user_id] = user.id }

  describe 'GET #feed' do
    let(:other_user) { create(:user, email: 'other@columbia.edu', uni: 'ou1234') }

    it 'filters lost items by type' do
      wallet = create(:lost_item, user: other_user, item_type: 'wallet', status: 'active')
      backpack = create(:lost_item, user: other_user, item_type: 'backpack', status: 'active')

      get :feed, params: { item_type: 'wallet' }

      expect(assigns(:lost_items)).to include(wallet)
      expect(assigns(:lost_items)).not_to include(backpack)
    end

    it 'filters by location tokenized' do
      phone = create(:lost_item, user: other_user, location: 'Lerner Alfredo Hall', status: 'active')
      laptop = create(:lost_item, user: other_user, location: 'Butler Library', status: 'active')

      get :feed, params: { location: 'Lerner' }

      expect(assigns(:lost_items)).to include(phone)
      expect(assigns(:lost_items)).not_to include(laptop)
    end

    it 'filters by date range' do
      old = create(:lost_item, user: other_user, lost_date: Date.parse('2025-10-01'), status: 'active')
      recent = create(:lost_item, user: other_user, lost_date: Date.parse('2025-11-05'), status: 'active')

      get :feed, params: { start_date: '2025-11-01', end_date: '2025-11-30' }

      expect(assigns(:lost_items)).to include(recent)
      expect(assigns(:lost_items)).not_to include(old)
    end

    it 'sorts by lost_date ascending and descending' do
      older = create(:lost_item, user: other_user, lost_date: Date.parse('2025-11-01'), status: 'active')
      newer = create(:lost_item, user: other_user, lost_date: Date.parse('2025-11-06'), status: 'active')
      get :feed, params: { sort: 'date_asc' }
      ids = assigns(:lost_items).to_a.map(&:id)
      expect(ids.index(older.id)).to be < ids.index(newer.id)

      get :feed, params: { sort: 'date_desc' }
      ids_desc = assigns(:lost_items).to_a.map(&:id)
      expect(ids_desc.index(newer.id)).to be < ids_desc.index(older.id)
    end
  end
end
require 'rails_helper'

RSpec.describe LostItemsController, type: :controller do
  let(:user) { create(:user) }
  let(:lost_item) { create(:lost_item, user: user) }
  let(:other_user) { create(:user) }

  before do
    session[:user_id] = user.id
  end

  describe 'GET #index' do
    it 'assigns lost items for the current user' do
      item1 = create(:lost_item, user: user)
      item2 = create(:lost_item, user: user)
      other_user_item = create(:lost_item, user: other_user)

      get :index
      
      expect(assigns(:lost_items)).to include(item1)
      expect(assigns(:lost_items)).to include(item2)
      expect(assigns(:lost_items)).not_to include(other_user_item)
    end

    it 'orders by lost_date desc' do
      item1 = create(:lost_item, user: user, lost_date: 2.days.ago)
      item2 = create(:lost_item, user: user, lost_date: Date.current)
      
      get :index
      
      expect(assigns(:lost_items).to_a).to eq([item2, item1])
    end

    it 'renders the index template' do
      get :index
      expect(response).to render_template(:index)
    end

    context 'when filtering by item_type' do
      it 'filters correctly' do
        phone = create(:lost_item, user: user, item_type: 'phone')
        wallet = create(:lost_item, user: user, item_type: 'wallet')
        
        get :index, params: { item_type: 'phone' }
        
        expect(assigns(:lost_items)).to include(phone)
        expect(assigns(:lost_items)).not_to include(wallet)
      end
    end

    context 'when filtering by location' do
      it 'filters correctly' do
        item1 = create(:lost_item, user: user, location: 'Butler Library')
        item2 = create(:lost_item, user: user, location: 'Low Library')
        
        get :index, params: { location: 'Butler Library' }
        
        expect(assigns(:lost_items)).to include(item1)
        expect(assigns(:lost_items)).not_to include(item2)
      end
    end
  end

  describe 'GET #show' do
    it 'assigns the requested lost item' do
      get :show, params: { id: lost_item.id }
      expect(assigns(:lost_item)).to eq(lost_item)
    end

    it 'assigns matches ordered by similarity' do
      match1 = create(:match, lost_item: lost_item, found_item: create(:found_item), similarity_score: 0.6)
      match2 = create(:match, lost_item: lost_item, found_item: create(:found_item), similarity_score: 0.9)
      
      get :show, params: { id: lost_item.id }
      
      expect(assigns(:matches).to_a).to include(match1, match2)
      expect(assigns(:matches).first.similarity_score).to be >= assigns(:matches).last.similarity_score
    end

    it 'renders the show template' do
      get :show, params: { id: lost_item.id }
      expect(response).to render_template(:show)
    end
  end

  describe 'GET #new' do
    it 'assigns a new lost item' do
      get :new
      expect(assigns(:lost_item)).to be_a_new(LostItem)
    end

    it 'renders the new template' do
      get :new
      expect(response).to render_template(:new)
    end
  end

  describe 'POST #create' do
    context 'with valid params' do
      let(:valid_params) do
        {
          lost_item: {
            item_type: 'phone',
            description: 'Lost iPhone',
            location: 'Butler Library',
            lost_date: Date.current
          }
        }
      end

      it 'creates a new lost item' do
        expect {
          post :create, params: valid_params
        }.to change { LostItem.count }.by(1)
      end

      it 'associates the item with the current user' do
        post :create, params: valid_params
        expect(LostItem.last.user).to eq(user)
      end

      it 'sets flash notice' do
        post :create, params: valid_params
        expect(flash[:notice]).to eq("Lost item posted successfully!")
      end

      it 'redirects to the lost item' do
        post :create, params: valid_params
        expect(response).to redirect_to(LostItem.last)
      end
    end

    context 'with invalid params' do
      let(:invalid_params) do
        {
          lost_item: {
            item_type: nil,
            description: '',
            location: nil
          }
        }
      end

      it 'does not create a new lost item' do
        expect {
          post :create, params: invalid_params
        }.not_to change { LostItem.count }
      end

      it 'renders new template' do
        post :create, params: invalid_params
        expect(response).to render_template(:new)
      end
    end
  end

  describe 'PATCH #mark_found' do
    it 'marks the item as found' do
      patch :mark_found, params: { id: lost_item.id }
      lost_item.reload
      expect(lost_item.status).to eq('found')
    end

    it 'sets flash notice' do
      patch :mark_found, params: { id: lost_item.id }
      expect(flash[:notice]).to eq('Item marked as found!')
    end

    it 'redirects to the lost item' do
      patch :mark_found, params: { id: lost_item.id }
      expect(response).to redirect_to(lost_item)
    end

    context 'when user is not the owner' do
      let(:other_item) { create(:lost_item, user: other_user) }

      it 'does not mark as found' do
        patch :mark_found, params: { id: other_item.id }
        other_item.reload
        expect(other_item.status).not_to eq('found')
      end

      it 'sets flash alert' do
        patch :mark_found, params: { id: other_item.id }
        expect(flash[:alert]).to eq("You can only mark your own items as found.")
      end
    end
  end

  describe 'PATCH #close' do
    it 'closes the lost item' do
      patch :close, params: { id: lost_item.id }
      lost_item.reload
      expect(lost_item.status).to eq('closed')
    end

    it 'sets flash notice' do
      patch :close, params: { id: lost_item.id }
      expect(flash[:notice]).to eq('Lost item post closed!')
    end

    it 'redirects to the lost item' do
      patch :close, params: { id: lost_item.id }
      expect(response).to redirect_to(lost_item)
    end

    context 'when user is not the owner' do
      let(:other_item) { create(:lost_item, user: other_user) }

      it 'does not close the item' do
        original_status = other_item.status
        patch :close, params: { id: other_item.id }
        other_item.reload
        expect(other_item.status).to eq(original_status)
      end

      it 'sets flash alert' do
        patch :close, params: { id: other_item.id }
        expect(flash[:alert]).to eq("You can only close your own lost item posts.")
      end
    end
  end

  describe 'GET #feed' do
    it 'assigns all active lost items' do
      active_item = create(:lost_item, status: 'active')
      found_item_status = create(:lost_item, status: 'found')
      
      get :feed
      
      expect(assigns(:lost_items)).to include(active_item)
      expect(assigns(:lost_items)).not_to include(found_item_status)
    end

    it 'includes user association' do
      get :feed
      expect(assigns(:lost_items)).to respond_to(:includes)
    end

    it 'assigns incoming requests for user found items' do
      found_item = create(:found_item, user: user)
      match = create(:match, found_item: found_item, claimer: other_user, status: 'pending')
      
      get :feed
      
      expect(assigns(:incoming_requests)).to include(match)
    end

    it 'excludes matches without claimer' do
      found_item = create(:found_item, user: user)
      create(:match, found_item: found_item, claimer: nil, status: 'pending')
      
      get :feed
      
      expect(assigns(:incoming_requests)).to be_empty
    end

    it 'only includes visible statuses' do
      found_item = create(:found_item, user: user)
      pending_match = create(:match, found_item: found_item, claimer: other_user, status: 'pending')
      matched_match = create(:match, found_item: found_item, claimer: other_user, status: 'matched')
      
      get :feed
      
      expect(assigns(:incoming_requests)).to include(pending_match)
      expect(assigns(:incoming_requests)).not_to include(matched_match)
    end

    it 'renders the feed template' do
      get :feed
      expect(response).to render_template(:feed)
    end
  end

  describe 'GET #all' do
    it 'assigns all lost items from all users' do
      user_item = create(:lost_item, user: user)
      other_item = create(:lost_item, user: other_user)
      
      get :all
      
      expect(assigns(:lost_items)).to include(user_item, other_item)
    end

    it 'sets @viewing_all to true' do
      get :all
      expect(assigns(:viewing_all)).to be true
    end

    it 'filters by item_type when provided' do
      phone_item = create(:lost_item, user: user, item_type: 'phone')
      laptop_item = create(:lost_item, user: user, item_type: 'laptop')
      
      get :all, params: { item_type: 'phone' }
      
      expect(assigns(:lost_items)).to include(phone_item)
      expect(assigns(:lost_items)).not_to include(laptop_item)
    end

    it 'filters by location when provided' do
      butler_item = create(:lost_item, user: user, location: 'Butler Library')
      mudd_item = create(:lost_item, user: user, location: 'Mudd Hall')
      
      get :all, params: { location: 'Butler Library' }
      
      expect(assigns(:lost_items)).to include(butler_item)
      expect(assigns(:lost_items)).not_to include(mudd_item)
    end

    it 'renders the index template' do
      get :all
      expect(response).to render_template(:index)
    end
  end

  describe 'GET #show' do
    it 'assigns matches for the lost item' do
      match = create(:match, lost_item: lost_item)
      
      get :show, params: { id: lost_item.id }
      
      expect(assigns(:matches)).to include(match)
    end

    it 'orders matches by similarity score desc' do
      match1 = create(:match, lost_item: lost_item, similarity_score: 0.5)
      match2 = create(:match, lost_item: lost_item, similarity_score: 0.9)
      
      get :show, params: { id: lost_item.id }
      
      expect(assigns(:matches).to_a).to eq([match2, match1])
    end
  end

  describe 'GET #suggestions' do
    let!(:found_item1) do
      create(:found_item,
        user: other_user,
        item_type: 'phone',
        description: 'iPhone blue',
        location: 'Butler Library',
        found_date: Date.current,
        status: 'active'
      )
    end

    let!(:found_item2) do
      create(:found_item,
        user: other_user,
        item_type: 'phone',
        description: 'Phone found',
        location: 'Low Library',
        found_date: Date.current,
        status: 'active'
      )
    end

    before do
      # Create a lost item that will match with found items
      lost_item.update!(item_type: 'phone', location: 'Butler Library', lost_date: Date.current)
    end

    context 'when user owns the lost item' do
      it 'assigns suggestions' do
        get :suggestions, params: { id: lost_item.id }
        expect(assigns(:suggestions)).not_to be_nil
      end

      it 'calls ItemMatcherService correctly' do
        expect(ItemMatcherService).to receive(:find_suggestions_for_lost_item)
          .with(lost_item, user)
          .and_call_original
        
        get :suggestions, params: { id: lost_item.id }
      end

      it 'excludes found items posted by the same user' do
        own_found_item = create(:found_item,
          user: user,
          item_type: 'phone',
          description: 'iPhone blue case found on campus',
          location: 'Butler Library',
          found_date: Date.current,
          status: 'active'
        )
        
        get :suggestions, params: { id: lost_item.id }
        
        suggestion_ids = assigns(:suggestions).map { |s| s[:found_item].id }
        expect(suggestion_ids).not_to include(own_found_item.id)
      end

      it 'renders the suggestions template' do
        get :suggestions, params: { id: lost_item.id }
        expect(response).to render_template(:suggestions)
      end

      it 'returns successful response' do
        get :suggestions, params: { id: lost_item.id }
        expect(response).to be_successful
      end
    end

    context 'when user does not own the lost item' do
      before do
        session[:user_id] = other_user.id
      end

      it 'does not assign suggestions' do
        get :suggestions, params: { id: lost_item.id }
        expect(assigns(:suggestions)).to be_nil
      end

      it 'redirects to the lost item page' do
        get :suggestions, params: { id: lost_item.id }
        expect(response).to redirect_to(lost_item)
      end

      it 'sets flash alert' do
        get :suggestions, params: { id: lost_item.id }
        expect(flash[:alert]).to eq("You can only view suggestions for your own lost items.")
      end

      it 'does not call ItemMatcherService' do
        expect(ItemMatcherService).not_to receive(:find_suggestions_for_lost_item)
        get :suggestions, params: { id: lost_item.id }
      end
    end
  end
end
