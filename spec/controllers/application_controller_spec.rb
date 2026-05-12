require 'rails_helper'

RSpec.describe ApplicationController, type: :controller do
  controller do
    def index
      render plain: 'OK'
    end
    
    def protected_action
      require_login
      render plain: 'Protected' if logged_in?
    end
    
    def verified_only_action
      require_verified_user
      render plain: 'Verified Only' if current_user&.verified?
    end
  end

  before do
    routes.draw do
      get 'index' => 'anonymous#index'
      get 'protected_action' => 'anonymous#protected_action'
      get 'verified_only_action' => 'anonymous#verified_only_action'
    end
  end

  describe '#current_user' do
    context 'when user is logged in' do
      let(:user) { create(:user) }
      
      before do
        session[:user_id] = user.id
      end
      
      it 'returns the current user' do
        expect(controller.send(:current_user)).to eq(user)
      end
      
      it 'caches the user in @current_user' do
        first_call = controller.send(:current_user)
        expect(User).not_to receive(:find)
        second_call = controller.send(:current_user)
        expect(first_call).to eq(second_call)
      end
    end
    
    context 'when user is not logged in' do
      it 'returns nil' do
        session[:user_id] = nil
        expect(controller.send(:current_user)).to be_nil
      end
    end
    
    context 'when user_id is invalid' do
      before do
        session[:user_id] = 99999
      end
      
      it 'clears the session and returns nil' do
        expect(controller.send(:current_user)).to be_nil
        expect(session[:user_id]).to be_nil
      end
    end
  end

  describe '#logged_in?' do
    context 'when user is logged in' do
      let(:user) { create(:user) }
      
      before do
        session[:user_id] = user.id
      end
      
      it 'returns true' do
        expect(controller.send(:logged_in?)).to be true
      end
    end
    
    context 'when user is not logged in' do
      it 'returns false' do
        session[:user_id] = nil
        expect(controller.send(:logged_in?)).to be false
      end
    end
  end

  describe '#require_login' do
    context 'when user is logged in' do
      let(:user) { create(:user) }
      
      before do
        session[:user_id] = user.id
      end
      
      it 'allows access' do
        get :protected_action
        expect(response.body).to eq('Protected')
      end
    end
    
    context 'when user is not logged in' do
      before do
        session[:user_id] = nil
      end
      
      it 'redirects to login page' do
        get :protected_action
        expect(response).to redirect_to(login_path)
      end
      
      it 'sets a flash alert' do
        get :protected_action
        expect(flash[:alert]).to eq('Please log in to access this page.')
      end
    end
  end

  describe '#require_verified_user' do
    context 'when user is verified' do
      let(:user) { create(:user, verified: true) }
      
      before do
        session[:user_id] = user.id
      end
      
      it 'allows access' do
        get :verified_only_action
        expect(response.body).to eq('Verified Only')
      end
    end
    
    context 'when user is not verified' do
      let(:user) { create(:user, verified: false) }
      
      before do
        session[:user_id] = user.id
      end
      
      it 'redirects to dashboard' do
        get :verified_only_action
        expect(response).to redirect_to(dashboard_path)
      end
      
      it 'sets a flash alert' do
        get :verified_only_action
        expect(flash[:alert]).to eq('Please verify your email to access this feature.')
      end
    end
    
    context 'when user is not logged in' do
      before do
        session[:user_id] = nil
      end
      
      it 'redirects to dashboard' do
        get :verified_only_action
        expect(response).to redirect_to(dashboard_path)
      end
    end
  end
end

