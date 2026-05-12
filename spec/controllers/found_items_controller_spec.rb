require 'rails_helper'

RSpec.describe FoundItemsController, type: :controller do
  let(:user) { create(:user) }
  let(:found_item) { create(:found_item, user: user) }

  before do
    session[:user_id] = user.id
  end

  describe 'GET #index' do
    it 'assigns all found items for the current user' do
      item1 = create(:found_item, user: user)
      item2 = create(:found_item, user: user)
      other_user_item = create(:found_item, user: create(:user))

      get :index
      
      expect(assigns(:found_items)).to include(item1)
      expect(assigns(:found_items)).to include(item2)
      expect(assigns(:found_items)).not_to include(other_user_item)
    end

    it 'orders by found_date desc' do
      item1 = create(:found_item, user: user, found_date: 2.days.ago)
      item2 = create(:found_item, user: user, found_date: Date.current)
      
      get :index
      
      expect(assigns(:found_items).to_a).to eq([item2, item1])
    end

    it 'renders the index template' do
      get :index
      expect(response).to render_template(:index)
    end
  end

  describe 'GET #show' do
    it 'assigns the requested found item' do
      get :show, params: { id: found_item.id }
      expect(assigns(:found_item)).to eq(found_item)
    end

    it 'renders the show template' do
      get :show, params: { id: found_item.id }
      expect(response).to render_template(:show)
    end
  end

  describe 'GET #new' do
    it 'assigns a new found item' do
      get :new
      expect(assigns(:found_item)).to be_a_new(FoundItem)
      expect(assigns(:found_item).found_date).to eq(Date.today)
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
          found_item: {
            item_type: 'phone',
            description: 'Found iPhone',
            location: 'Butler Library',
            found_date: Date.current
          }
        }
      end

      it 'creates a new found item' do
        expect {
          post :create, params: valid_params
        }.to change { FoundItem.count }.by(1)
      end

      it 'associates the item with the current user' do
        post :create, params: valid_params
        expect(FoundItem.last.user).to eq(user)
      end

      it 'does not set flash notice immediately (since verification questions follow)' do
        post :create, params: valid_params
        expect(flash[:notice]).to be_nil
      end

      it 'redirects to the verification questions page' do
        post :create, params: valid_params
        expect(response).to redirect_to(new_found_item_verification_question_path(FoundItem.last))
      end
    end

    context 'with invalid params' do
      let(:invalid_params) do
        {
          found_item: {
            item_type: nil,
            description: '',
            location: nil
          }
        }
      end

      it 'does not create a new found item' do
        expect {
          post :create, params: invalid_params
        }.not_to change { FoundItem.count }
      end

      it 'sets flash alert' do
        post :create, params: invalid_params
        expect(flash[:alert]).to eq("Please fix the errors below.")
      end

      it 'renders new template' do
        post :create, params: invalid_params
        expect(response).to render_template(:new)
      end
    end
  end

  describe 'PATCH #mark_returned' do
    it 'marks the item as returned' do
      patch :mark_returned, params: { id: found_item.id }
      found_item.reload
      expect(found_item.status).to eq('returned')
    end

    it 'sets flash notice' do
      patch :mark_returned, params: { id: found_item.id }
      expect(flash[:notice]).to eq("🎉 Item marked as returned! Reputation +5.")
    end

    it 'redirects to the found item' do
      patch :mark_returned, params: { id: found_item.id }
      expect(response).to redirect_to(found_item)
    end

    context 'when user is not the owner' do
      let(:other_user) { create(:user) }
      let(:other_item) { create(:found_item, user: other_user) }

      it 'does not mark as returned' do
        original_status = other_item.status
        patch :mark_returned, params: { id: other_item.id }
        other_item.reload
        expect(other_item.status).to eq(original_status)
      end

      it 'sets flash alert' do
        patch :mark_returned, params: { id: other_item.id }
        expect(flash[:alert]).to eq("Could not mark as returned.")
      end
    end
  end

  describe 'PATCH #claim' do
    let(:other_user) { create(:user) }
    let(:other_item) { create(:found_item, user: other_user, status: 'active') }

    context 'when user is not the owner' do
      it 'creates a new match' do
        expect {
          patch :claim, params: { id: other_item.id }
        }.to change { Match.count }.by(1)
      end

      it 'sets match status to pending' do
        patch :claim, params: { id: other_item.id }
        match = Match.last
        expect(match.status).to eq('pending')
      end

      it 'associates current user as claimer' do
        patch :claim, params: { id: other_item.id }
        match = Match.last
        expect(match.claimer).to eq(user)
      end

      it 'sets similarity_score' do
        patch :claim, params: { id: other_item.id }
        match = Match.last
        expect(match.similarity_score).to eq(1.0)
      end

      it 'sets flash notice' do
        patch :claim, params: { id: other_item.id }
        expect(flash[:notice]).to eq("✅ Claim request sent to the poster!")
      end

      it 'redirects to feed' do
        patch :claim, params: { id: other_item.id }
        expect(response).to redirect_to(feed_found_items_path)
      end
    end

    context 'when user is the owner' do
      it 'does not create a match' do
        expect {
          patch :claim, params: { id: found_item.id }
        }.not_to change { Match.count }
      end

      it 'sets flash alert' do
        patch :claim, params: { id: found_item.id }
        expect(flash[:alert]).to eq("You cannot claim this item.")
      end
    end

    context 'when item is not active' do
      let(:returned_item) { create(:found_item, user: other_user, status: 'returned') }

      it 'does not create a match' do
        expect {
          patch :claim, params: { id: returned_item.id }
        }.not_to change { Match.count }
      end
    end
  end

  describe 'PATCH #close' do
    it 'closes the found item' do
      patch :close, params: { id: found_item.id }
      found_item.reload
      expect(found_item.status).to eq('closed')
    end

    it 'sets flash notice' do
      patch :close, params: { id: found_item.id }
      expect(flash[:notice]).to eq("📦 Listing closed successfully.")
    end

    it 'redirects to the found item' do
      patch :close, params: { id: found_item.id }
      expect(response).to redirect_to(found_item)
    end

    context 'when user is not the owner' do
      let(:other_item) { create(:found_item, user: create(:user)) }

      it 'does not close the item' do
        original_status = other_item.status
        patch :close, params: { id: other_item.id }
        other_item.reload
        expect(other_item.status).to eq(original_status)
      end

      it 'sets flash alert' do
        patch :close, params: { id: other_item.id }
        expect(flash[:alert]).to eq("Could not close this listing.")
      end
    end
  end

  describe 'GET #feed' do
    let(:other_user) { create(:user, email: 'other@columbia.edu', uni: 'ou1234') }

    it 'assigns all active found items' do
      active_item = create(:found_item, user: other_user, status: 'active')
      returned_item = create(:found_item, user: other_user, status: 'returned')
      
      get :feed
      
      expect(assigns(:found_items)).to include(active_item)
      expect(assigns(:found_items)).not_to include(returned_item)
    end

    it 'includes user association' do
      get :feed
      expect(assigns(:found_items)).to respond_to(:includes)
    end

    it 'assigns incoming requests for user' do
      other_item = create(:found_item, user: user)
      match = create(:match, found_item: other_item, claimer: other_user, status: 'pending')
      
      get :feed
      
      expect(assigns(:incoming_requests)).to include(match)
    end

    it 'excludes matches without claimer from incoming requests' do
      other_item = create(:found_item, user: user)
      create(:match, found_item: other_item, claimer: nil, status: 'pending')
      
      get :feed
      
      expect(assigns(:incoming_requests)).to be_empty
    end

    it 'only includes specific statuses in incoming requests' do
      other_item = create(:found_item, user: user)
      pending_match = create(:match, found_item: other_item, claimer: other_user, status: 'pending')
      matched_match = create(:match, found_item: other_item, claimer: other_user, status: 'matched')
      
      get :feed
      
      expect(assigns(:incoming_requests)).to include(pending_match)
      expect(assigns(:incoming_requests)).not_to include(matched_match)
    end

    it 'renders the feed template' do
      get :feed
      expect(response).to render_template(:feed)
    end

    it 'filters by item_type when provided' do
      phone_item = create(:found_item, user: other_user, item_type: 'phone', status: 'active')
      wallet_item = create(:found_item, user: other_user, item_type: 'wallet', status: 'active')

      get :feed, params: { item_type: 'phone' }

      expect(assigns(:found_items)).to include(phone_item)
      expect(assigns(:found_items)).not_to include(wallet_item)
    end

    it 'filters by partial location tokenized match' do
      phone_item = create(:found_item, user: other_user, location: 'Lerner Alfredo Hall', status: 'active')
      laptop_item = create(:found_item, user: other_user, location: 'Butler Library', status: 'active')

      get :feed, params: { location: 'Lerner' }

      expect(assigns(:found_items)).to include(phone_item)
      expect(assigns(:found_items)).not_to include(laptop_item)
    end

    it 'filters by date range' do
      old_item = create(:found_item, user: other_user, found_date: Date.parse('2025-10-01'), status: 'active')
      recent_item = create(:found_item, user: other_user, found_date: Date.parse('2025-11-05'), status: 'active')

      get :feed, params: { start_date: '2025-11-01', end_date: '2025-11-30' }

      expect(assigns(:found_items)).to include(recent_item)
      expect(assigns(:found_items)).not_to include(old_item)
    end

      it 'sorts by found_date ascending when sort=date_asc' do
        older = create(:found_item, user: other_user, found_date: Date.parse('2025-11-01'), status: 'active')
        newer = create(:found_item, user: other_user, found_date: Date.parse('2025-11-06'), status: 'active')

        get :feed, params: { sort: 'date_asc' }

        ids = assigns(:found_items).to_a.map(&:id)
        expect(ids.index(older.id)).to be < ids.index(newer.id)
      end

      it 'sorts by found_date descending by default or when sort=date_desc' do
        older = create(:found_item, user: other_user, found_date: Date.parse('2025-11-01'), status: 'active')
        newer = create(:found_item, user: other_user, found_date: Date.parse('2025-11-06'), status: 'active')

        get :feed
        ids_default = assigns(:found_items).to_a.map(&:id)
        expect(ids_default.index(newer.id)).to be < ids_default.index(older.id)

        get :feed, params: { sort: 'date_desc' }
        ids_desc = assigns(:found_items).to_a.map(&:id)
        expect(ids_desc.index(newer.id)).to be < ids_desc.index(older.id)
      end

    it 'sorts by found_date descending by default or when sort=date_desc' do
      older = create(:found_item, user: other_user, found_date: Date.parse('2025-11-01'), status: 'active')
      newer = create(:found_item, user: other_user, found_date: Date.parse('2025-11-06'), status: 'active')

      get :feed
      expect(assigns(:found_items).to_a.map(&:id)).to include(newer.id, older.id)

      get :feed, params: { sort: 'date_desc' }
      expect(assigns(:found_items).to_a.first).to eq(newer)
    end
  end

  describe 'login requirement' do
    before do
      session[:user_id] = nil
    end

    it 'redirects to login for new action' do
      get :new
      expect(response).to redirect_to(login_path)
    end

    it 'redirects to login for create action' do
      post :create, params: { found_item: { item_type: 'phone' } }
      expect(response).to redirect_to(login_path)
    end

    it 'allows index without login' do
      session[:user_id] = user.id
      get :index
      expect(response).to have_http_status(:success)
    end
  end
end
