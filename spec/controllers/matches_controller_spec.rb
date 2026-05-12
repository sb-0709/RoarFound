require 'rails_helper'

RSpec.describe MatchesController, type: :controller do
  let(:user) { create(:user) }
  let(:other_user) { create(:user) }
  let(:found_item) { create(:found_item, user: user) }
  let(:lost_item) { create(:lost_item, user: other_user) }
  let(:match) { create(:match, found_item: found_item, lost_item: lost_item, claimer: other_user) }

  before do
    session[:user_id] = user.id
  end

  describe 'GET #index' do
    context 'when user is logged in' do
      it 'assigns matches where user is claimer' do
        match_with_other_user = create(:match, claimer: user, found_item: create(:found_item, user: other_user))
        match_without_claimer = create(:match, claimer: nil, found_item: create(:found_item, user: other_user))
        
        get :index
        expect(assigns(:claimer_matches)).to include(match_with_other_user)
        expect(assigns(:claimer_matches)).not_to include(match_without_claimer)
      end

      it 'assigns matches where user is founder' do
        other_match = create(:match, found_item: found_item, claimer: other_user)
        
        get :index
        expect(assigns(:founder_matches)).to include(other_match)
      end

      it 'excludes matches without claimer from founder_matches' do
        create(:match, found_item: found_item, claimer: nil)
        
        get :index
        expect(assigns(:founder_matches)).to be_empty
      end

      it 'orders matches by created_at desc' do
        match1 = create(:match, found_item: create(:found_item, user: user), claimer: other_user, created_at: 2.days.ago)
        match2 = create(:match, found_item: create(:found_item, user: user), claimer: other_user, created_at: 1.day.ago)
        
        get :index
        expect(assigns(:founder_matches).to_a).to eq([match2, match1])
      end

      it 'loads unread notifications when available' do
        notification = create(:notification, user: user, read: false)
        
        get :index
        expect(assigns(:notifications)).to include(notification)
      end

      it 'handles notifications table not existing gracefully' do
        get :index
        expect(assigns(:notifications)).to eq([])
      end
    end
  end

  describe 'GET #show' do
    it 'assigns the requested match' do
      get :show, params: { id: match.id }
      expect(assigns(:match)).to eq(match)
    end

    it 'renders the show template' do
      get :show, params: { id: match.id }
      expect(response).to render_template(:show)
    end
  end

  describe 'POST #claim' do
    let(:unclaimed_item) { create(:found_item, user: other_user) }

    context 'when match has no claimer' do
      let(:new_match) { create(:match, found_item: unclaimed_item, lost_item: lost_item, claimer: nil) }

      it 'updates match with claimer' do
        post :claim, params: { id: new_match.id }
        new_match.reload
        expect(new_match.claimer).to eq(user)
        expect(new_match.status).to eq('pending')
      end

      it 'sets flash notice' do
        post :claim, params: { id: new_match.id }
        expect(flash[:notice]).to eq("Claim submitted.")
      end

      it 'redirects to matches_path' do
        post :claim, params: { id: new_match.id }
        expect(response).to redirect_to(matches_path)
      end
    end

    context 'when match already has a claimer' do
      it 'does not update the match' do
        expect {
          post :claim, params: { id: match.id }
        }.not_to change { match.reload.claimer_id }
      end

      it 'sets flash alert' do
        post :claim, params: { id: match.id }
        expect(flash[:alert]).to eq("This match is already claimed.")
      end

      it 'redirects to matches_path' do
        post :claim, params: { id: match.id }
        expect(response).to redirect_to(matches_path)
      end
    end

    context 'when user tries to claim their own found item' do
      let(:own_item) { create(:found_item, user: user) }
      let(:own_match) { create(:match, found_item: own_item, claimer: nil) }

      it 'does not update the match' do
        expect {
          post :claim, params: { id: own_match.id }
        }.not_to change { own_match.reload.claimer_id }
      end

      it 'sets flash alert' do
        post :claim, params: { id: own_match.id }
        expect(flash[:alert]).to eq("You cannot claim your own found item.")
      end
    end
  end

  describe 'POST #approve' do
    context 'when user is the owner of the found item' do
      it 'updates match status to approved' do
        post :approve, params: { id: match.id }
        match.reload
        expect(match.status).to eq('approved')
      end

      it 'marks found_item as found' do
        post :approve, params: { id: match.id }
        found_item.reload
        expect(found_item.status).to eq('found')
      end

      it 'marks lost_item as found if present' do
        post :approve, params: { id: match.id }
        lost_item.reload
        expect(lost_item.status).to eq('found')
      end

      it 'cancels other pending matches for the same found_item' do
        other_match = create(:match, found_item: found_item, status: 'pending')
        post :approve, params: { id: match.id }
        other_match.reload
        expect(other_match.status).to eq('cancelled')
      end

      it 'does not cancel other matches that are already approved/rejected' do
        other_match = create(:match, found_item: found_item, status: 'rejected')
        post :approve, params: { id: match.id }
        other_match.reload
        expect(other_match.status).to eq('rejected')
      end

      it 'redirects to matches_path' do
        post :approve, params: { id: match.id }
        expect(response).to redirect_to(matches_path)
      end

      it 'works with transaction' do
        expect {
          post :approve, params: { id: match.id }
        }.not_to raise_error
      end
    end

    context 'when user is not the owner' do
      before do
        session[:user_id] = other_user.id
      end

      it 'redirects with alert' do
        post :approve, params: { id: match.id }
        expect(response).to redirect_to(matches_path)
        expect(flash[:alert]).to eq("Not authorized.")
      end

      it 'does not update the match' do
        post :approve, params: { id: match.id }
        match.reload
        expect(match.status).not_to eq('approved')
      end
    end
  end

  describe 'POST #reject' do
    context 'when user is the owner of the found item' do
      it 'updates match status to rejected' do
        post :reject, params: { id: match.id }
        match.reload
        expect(match.status).to eq('rejected')
      end

      it 'sets flash alert' do
        post :reject, params: { id: match.id }
        expect(flash[:alert]).to eq("❌ Match rejected.")
      end

      it 'redirects to matches_path' do
        post :reject, params: { id: match.id }
        expect(response).to redirect_to(matches_path)
      end
    end

    context 'when user is not the owner' do
      before do
        session[:user_id] = other_user.id
      end

      it 'does not update the match' do
        post :reject, params: { id: match.id }
        match.reload
        expect(match.status).not_to eq('rejected')
      end

      it 'sets flash alert' do
        post :reject, params: { id: match.id }
        expect(flash[:alert]).to eq("You cannot reject this match.")
      end

      it 'redirects to matches_path' do
        post :reject, params: { id: match.id }
        expect(response).to redirect_to(matches_path)
      end
    end
  end

  describe '#set_match' do
    it 'finds the correct match' do
      get :show, params: { id: match.id }
      expect(controller.instance_variable_get(:@match)).to eq(match)
    end
  end
end
