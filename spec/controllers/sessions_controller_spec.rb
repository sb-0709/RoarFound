require 'rails_helper'

RSpec.describe SessionsController, type: :controller do
  let(:user) { create(:user, verified: true) }
  
  describe 'GET #new' do
    context 'when user is not logged in' do
      it 'returns http success' do
        get :new
        expect(response).to have_http_status(:success)
      end

      it 'renders the new template' do
        get :new
        expect(response).to render_template(:new)
      end
    end

    context 'when user is already logged in' do
      before do
        session[:user_id] = user.id
      end

      it 'redirects to dashboard' do
        get :new
        expect(response).to redirect_to(dashboard_path)
      end

      it 'does not render the login form' do
        get :new
        expect(response).not_to render_template(:new)
      end
    end
  end

  describe 'POST #create' do
    let(:valid_credentials) do
      {
        email: user.email,
        password: 'password123'
      }
    end

    context 'with valid credentials' do
      context 'when user is verified' do
        it 'sets the user_id in session' do
          post :create, params: valid_credentials
          expect(session[:user_id]).to eq(user.id)
        end

        it 'redirects to dashboard' do
          post :create, params: valid_credentials
          expect(response).to redirect_to(dashboard_path)
        end

        it 'sets a success notice' do
          post :create, params: valid_credentials
          expect(flash[:notice]).to eq('Successfully logged in!')
        end

        it 'authenticates the user' do
          post :create, params: valid_credentials
          expect(session[:user_id]).to eq(user.id)
        end
      end

      context 'when user is not verified' do
        let(:unverified_user) { create(:user, verified: false) }
        let(:unverified_credentials) do
          {
            email: unverified_user.email,
            password: 'password123'
          }
        end

        it 'does not set the user_id in session' do
          post :create, params: unverified_credentials
          expect(session[:user_id]).to be_nil
        end

        it 'renders the new template' do
          post :create, params: unverified_credentials
          expect(response).to render_template(:new)
        end

        it 'sets an alert message' do
          post :create, params: unverified_credentials
          expect(flash[:alert]).to eq('Please verify your email before logging in.')
        end

        it 'does not redirect' do
          post :create, params: unverified_credentials
          expect(response).not_to redirect_to(dashboard_path)
        end
      end
    end

    context 'with invalid email' do
      it 'does not set the user_id in session' do
        post :create, params: { email: 'wrong@columbia.edu', password: 'password123' }
        expect(session[:user_id]).to be_nil
      end

      it 'renders the new template' do
        post :create, params: { email: 'wrong@columbia.edu', password: 'password123' }
        expect(response).to render_template(:new)
      end

      it 'sets an alert message' do
        post :create, params: { email: 'wrong@columbia.edu', password: 'password123' }
        expect(flash[:alert]).to eq('Invalid email or password.')
      end
    end

    context 'with invalid password' do
      it 'does not set the user_id in session' do
        post :create, params: { email: user.email, password: 'wrongpassword' }
        expect(session[:user_id]).to be_nil
      end

      it 'renders the new template' do
        post :create, params: { email: user.email, password: 'wrongpassword' }
        expect(response).to render_template(:new)
      end

      it 'sets an alert message' do
        post :create, params: { email: user.email, password: 'wrongpassword' }
        expect(flash[:alert]).to eq('Invalid email or password.')
      end
    end

    context 'with missing credentials' do
      it 'handles missing email gracefully' do
        post :create, params: { password: 'password123' }
        expect(session[:user_id]).to be_nil
        expect(flash[:alert]).to eq('Invalid email or password.')
      end

      it 'handles missing password gracefully' do
        post :create, params: { email: user.email }
        expect(session[:user_id]).to be_nil
        expect(flash[:alert]).to eq('Invalid email or password.')
      end

      it 'handles completely empty params' do
        post :create, params: {}
        expect(session[:user_id]).to be_nil
        expect(flash[:alert]).to eq('Invalid email or password.')
      end
    end
  end

  describe 'DELETE #destroy' do
    context 'when user is logged in' do
      before do
        session[:user_id] = user.id
      end

      it 'clears the user_id from session' do
        delete :destroy
        expect(session[:user_id]).to be_nil
      end

      it 'redirects to root path' do
        delete :destroy
        expect(response).to redirect_to(root_path)
      end

      it 'sets a success notice' do
        delete :destroy
        expect(flash[:notice]).to eq('Successfully logged out!')
      end

      it 'logs out the user' do
        expect(session[:user_id]).to eq(user.id)
        delete :destroy
        expect(session[:user_id]).to be_nil
      end
    end

    context 'when user is not logged in' do
      before do
        session[:user_id] = nil
      end

      it 'redirects to root path' do
        delete :destroy
        expect(response).to redirect_to(root_path)
      end

      it 'sets a success notice' do
        delete :destroy
        expect(flash[:notice]).to eq('Successfully logged out!')
      end

      it 'session remains nil' do
        delete :destroy
        expect(session[:user_id]).to be_nil
      end
    end

    context 'multiple logout calls' do
      before do
        session[:user_id] = user.id
      end

      it 'can be called multiple times without error' do
        delete :destroy
        expect(session[:user_id]).to be_nil
        
        delete :destroy
        expect(session[:user_id]).to be_nil
        expect(response).to redirect_to(root_path)
      end
    end
  end
end

