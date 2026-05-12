require 'rails_helper'

RSpec.describe PagesController, type: :controller do
  describe 'GET #home' do
    it 'returns http success' do
      get :home
      expect(response).to have_http_status(:success)
    end

    it 'renders the home template' do
      get :home
      expect(response).to render_template(:home)
    end

    context 'when user is logged in' do
      let(:user) { create(:user) }
      
      before do
        session[:user_id] = user.id
      end

      it 'returns http success' do
        get :home
        expect(response).to have_http_status(:success)
      end

      it 'has access to current_user' do
        get :home
        expect(controller.send(:current_user)).to eq(user)
      end
    end

    context 'when user is not logged in' do
      before do
        session[:user_id] = nil
      end

      it 'returns http success' do
        get :home
        expect(response).to have_http_status(:success)
      end

      it 'current_user is nil' do
        get :home
        expect(controller.send(:current_user)).to be_nil
      end
    end
  end
end

