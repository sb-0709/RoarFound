require 'rails_helper'

RSpec.describe VerificationQuestionsController, type: :controller do
  let(:user) { create(:user) }
  let(:found_item) { create(:found_item, user: user) }

  before do
    session[:user_id] = user.id
  end

  describe "GET #new" do
    it "assigns a new set of verification questions" do
      get :new, params: { found_item_id: found_item.id }
      expect(assigns(:questions).size).to eq(3)
      expect(assigns(:questions).first).to be_a(VerificationQuestion)
      expect(response).to render_template(:new)
    end

    it "requires login" do
      session[:user_id] = nil
      get :new, params: { found_item_id: found_item.id }
      expect(response).to redirect_to(login_path)
    end
  end

  describe "POST #create" do
    context "when skipping verification questions" do
      it "redirects to feed with skip notice" do
        post :create, params: { found_item_id: found_item.id, commit: "Skip" }
        expect(flash[:notice]).to eq("✅ Item posted successfully without verification questions.")
        expect(response).to redirect_to(feed_found_items_path)
      end
    end

    context "when creating valid questions" do
      let(:valid_questions_params) do
        {
          "0" => {
            question: "What color is the wallet?",
            option_a: "Brown",
            option_b: "Black",
            option_c: "Blue",
            option_d: "Red",
            correct_option: "A"
          },
          "1" => {
            question: "Where was it found?",
            option_a: "Butler",
            option_b: "Low",
            option_c: "Hamilton",
            option_d: "Lerner",
            correct_option: "C"
          }
        }
      end

      it "creates verification questions for the found item" do
        expect {
          post :create, params: { found_item_id: found_item.id, verification_questions: valid_questions_params }
        }.to change { VerificationQuestion.count }.by(2)

        expect(flash[:notice]).to eq("✅ Item posted with verification questions!")
        expect(response).to redirect_to(feed_found_items_path)
      end
    end

    context "when questions are blank" do
      let(:blank_params) do
        {
          "0" => { question: "", option_a: "", option_b: "", option_c: "", option_d: "", correct_option: "" }
        }
      end

      it "does not create any verification questions" do
        expect {
          post :create, params: { found_item_id: found_item.id, verification_questions: blank_params }
        }.not_to change { VerificationQuestion.count }

        expect(flash[:notice]).to eq("✅ Item posted with verification questions!")
        expect(response).to redirect_to(feed_found_items_path)
      end
    end

    context "when not logged in" do
      before { session[:user_id] = nil }

      it "redirects to login" do
        post :create, params: { found_item_id: found_item.id, verification_questions: {} }
        expect(response).to redirect_to(login_path)
      end
    end
  end
end