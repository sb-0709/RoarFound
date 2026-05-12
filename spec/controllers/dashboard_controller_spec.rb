require 'rails_helper'

RSpec.describe DashboardController, type: :controller do
  let(:user) { create(:user) }
  
  before do
    session[:user_id] = user.id
  end

  describe 'GET #index' do
    context 'when user is logged in' do
      it 'returns http success' do
        get :index
        expect(response).to have_http_status(:success)
      end

      it 'assigns @user' do
        get :index
        expect(assigns(:user)).to eq(user)
      end

      it 'assigns @lost_items with recent active items' do
        lost_item1 = create(:lost_item, user: user, status: 'active', created_at: 1.day.ago)
        lost_item2 = create(:lost_item, user: user, status: 'active', created_at: 2.days.ago)
        create(:lost_item, user: user, status: 'closed', created_at: 1.day.ago)
        create(:lost_item, user: user, status: 'active', created_at: 31.days.ago)
        
        get :index
        expect(assigns(:lost_items)).to include(lost_item1, lost_item2)
        expect(assigns(:lost_items).count).to be <= 5
      end

      it 'assigns @found_items with recent active items' do
        found_item1 = create(:found_item, user: user, status: 'active', created_at: 1.day.ago)
        found_item2 = create(:found_item, user: user, status: 'active', created_at: 2.days.ago)
        create(:found_item, user: user, status: 'returned', created_at: 1.day.ago)
        create(:found_item, user: user, status: 'active', created_at: 31.days.ago)
        
        get :index
        expect(assigns(:found_items)).to include(found_item1, found_item2)
        expect(assigns(:found_items).count).to be <= 5
      end

      it 'assigns @pending_requests_for_claimer' do
        found_item = create(:found_item)
        match = create(:match, claimer: user, found_item: found_item, status: 'pending')
        
        get :index
        expect(assigns(:pending_requests_for_claimer)).to include(match)
      end

      it 'assigns @pending_requests_for_founder' do
        found_item = create(:found_item, user: user)
        other_user = create(:user, email: 'other@columbia.edu', uni: 'ou1234')
        match = create(:match, found_item: found_item, claimer: other_user, status: 'pending')
        
        get :index
        expect(assigns(:pending_requests_for_founder)).to include(match)
      end

      it 'assigns @claimer_pending_count' do
        found_item = create(:found_item)
        create(:match, claimer: user, found_item: found_item, status: 'pending')
        create(:match, claimer: user, found_item: found_item, status: 'pending')
        create(:match, claimer: user, found_item: found_item, status: 'approved')
        
        get :index
        expect(assigns(:claimer_pending_count)).to eq(2)
      end

      it 'assigns @founder_pending_count' do
        found_item = create(:found_item, user: user)
        other_user = create(:user, email: 'other@columbia.edu', uni: 'ou1234')
        create(:match, found_item: found_item, claimer: other_user, status: 'pending')
        create(:match, found_item: found_item, claimer: other_user, status: 'pending')
        create(:match, found_item: found_item, claimer: other_user, status: 'approved')
        
        get :index
        expect(assigns(:founder_pending_count)).to eq(2)
      end

      it 'assigns @pending_matches with founder requests when available' do
        found_item = create(:found_item, user: user)
        other_user = create(:user, email: 'other@columbia.edu', uni: 'ou1234')
        founder_match = create(:match, found_item: found_item, claimer: other_user, status: 'pending')
        
        get :index
        expect(assigns(:pending_matches)).to eq([founder_match])
      end

      it 'assigns @pending_matches with claimer requests when no founder requests' do
        found_item = create(:found_item)
        claimer_match = create(:match, found_item: found_item, claimer: user, status: 'pending')
        
        get :index
        expect(assigns(:pending_matches)).to eq([claimer_match])
      end

      it 'assigns @recent_activity' do
        get :index
        expect(assigns(:recent_activity)).to be_an(Array)
      end

      it 'assigns @recent_notifications' do
        notification1 = create(:notification, user: user, read: false, created_at: 1.day.ago)
        notification2 = create(:notification, user: user, read: false, created_at: 2.days.ago)
        create(:notification, user: user, read: true, created_at: 1.day.ago)
        
        get :index
        recent_notifications = assigns(:recent_notifications)
        expect(recent_notifications).to respond_to(:each)
        expect(recent_notifications.to_a).to include(notification1, notification2)
        expect(recent_notifications.count).to be <= 5
      end

      describe 'recent activity' do
        it 'includes recent lost items' do
          lost_item = create(:lost_item, user: user, item_type: 'phone', created_at: 1.day.ago)
          
          get :index
          activities = assigns(:recent_activity)
          lost_activity = activities.find { |a| a[:type] == 'lost_item' && a[:item] == lost_item }
          
          expect(lost_activity).not_to be_nil
          expect(lost_activity[:description]).to eq('Posted lost phone')
        end

        it 'includes recent found items' do
          found_item = create(:found_item, user: user, item_type: 'laptop', created_at: 1.day.ago)
          
          get :index
          activities = assigns(:recent_activity)
          found_activity = activities.find { |a| a[:type] == 'found_item' && a[:item] == found_item }
          
          expect(found_activity).not_to be_nil
          expect(found_activity[:description]).to eq('Posted found laptop')
        end

        it 'includes recent matches' do
          lost_item = create(:lost_item, user: user, created_at: 1.day.ago)
          found_item = create(:found_item, created_at: 1.day.ago)
          match = create(:match, lost_item: lost_item, found_item: found_item, similarity_score: 0.85, created_at: 1.day.ago)
          
          get :index
          activities = assigns(:recent_activity)
          match_activity = activities.find { |a| a[:type] == 'match' && a[:item] == match }
          
          expect(match_activity).not_to be_nil
          expect(match_activity[:description]).to include('85% similarity')
        end

        it 'limits activities to 10 items' do
          15.times { create(:lost_item, user: user, created_at: rand(1..29).days.ago) }
          
          get :index
          expect(assigns(:recent_activity).count).to eq(10)
        end

        it 'sorts activities by date in descending order' do
          old_item = create(:lost_item, user: user, created_at: 5.days.ago)
          new_item = create(:lost_item, user: user, created_at: 1.day.ago)
          
          get :index
          activities = assigns(:recent_activity)
          
          expect(activities.first[:item]).to eq(new_item)
          expect(activities.last[:item]).to eq(old_item)
        end

        it 'only includes activities from the last 30 days' do
          recent_item = create(:lost_item, user: user, lost_date: 15.days.ago, created_at: 15.days.ago)
          old_item = create(:lost_item, user: user, lost_date: 35.days.ago, created_at: 35.days.ago)
          
          get :index
          activities = assigns(:recent_activity)
          item_ids = activities.map { |a| a[:item].id }
          
          expect(item_ids).to include(recent_item.id)
          expect(item_ids).not_to include(old_item.id)
        end
      end
    end

    context 'when user is not logged in' do
      before do
        session[:user_id] = nil
      end

      it 'redirects to login page' do
        get :index
        expect(response).to redirect_to(login_path)
      end

      it 'sets a flash alert' do
        get :index
        expect(flash[:alert]).to eq('Please log in to access this page.')
      end
    end
  end
end

