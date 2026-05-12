require 'rails_helper'

RSpec.describe NotificationsController, type: :controller do
  let(:user) { create(:user) }
  let(:notification) { create(:notification, user: user, read: false) }

  before do
    session[:user_id] = user.id
  end

  describe 'GET #index' do
    it 'assigns all notifications for the current user' do
      notification1 = create(:notification, user: user)
      notification2 = create(:notification, user: user)
      other_user_notification = create(:notification, user: create(:user))

      get :index
      
      expect(assigns(:notifications)).to include(notification1)
      expect(assigns(:notifications)).to include(notification2)
      expect(assigns(:notifications)).not_to include(other_user_notification)
    end

    it 'orders notifications by created_at desc' do
      notification1 = create(:notification, user: user, created_at: 2.days.ago)
      notification2 = create(:notification, user: user, created_at: 1.day.ago)
      
      get :index
      
      expect(assigns(:notifications).to_a).to eq([notification2, notification1])
    end

    it 'returns success' do
      get :index
      expect(response).to have_http_status(:success)
    end
  end

  describe 'PATCH #mark_read' do
    it 'marks the notification as read' do
      patch :mark_read, params: { id: notification.id }
      notification.reload
      expect(notification.read).to be true
    end

    it 'redirects back' do
      patch :mark_read, params: { id: notification.id }
      expect(response).to redirect_to(notifications_path)
    end

    it 'only marks notifications belonging to current user' do
      other_user = create(:user)
      other_notification = create(:notification, user: other_user)
      
      expect {
        patch :mark_read, params: { id: other_notification.id }
      }.to raise_error(ActiveRecord::RecordNotFound)
    end
  end
end
