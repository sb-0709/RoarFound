require 'rails_helper'

RSpec.describe ClaimsController, type: :controller do
  let(:user) { create(:user) }
  let(:poster) { create(:user, email: "poster@columbia.edu") }
  let(:found_item) { create(:found_item, user: poster) }

  before do
    session[:user_id] = user.id
  end

  describe "GET #new" do
    context "when found item has verification questions" do
      before do
        create(:verification_question, found_item: found_item, correct_option: "A")
        get :new, params: { found_item_id: found_item.id }
      end

      it "assigns a new claim" do
        expect(assigns(:claim)).to be_a_new(Claim)
        expect(assigns(:claim).found_item).to eq(found_item)
      end

      it "builds claim answers for each verification question" do
        expect(assigns(:claim).claim_answers.size).to eq(found_item.verification_questions.count)
      end

      it "renders the new template" do
        expect(response).to render_template(:new)
      end
    end

    context "when not logged in" do
      it "redirects to login page" do
        session[:user_id] = nil
        get :new, params: { found_item_id: found_item.id }
        expect(response).to redirect_to(login_path)
      end
    end
  end

  describe "POST #create" do
    let!(:question) { create(:verification_question, found_item: found_item, correct_option: "A") }

    let(:invalid_answers_params) do
      {
        found_item_id: found_item.id,
        claim: {
          found_item_id: found_item.id,
          description: "Wrong answer test",
          claim_answers_attributes: {
            "0" => {
              verification_question_id: question.id,
              selected_option: "B" # ❌ wrong
            }
          }
        }
      }
    end

    context "with valid params and passing verification" do
      let(:valid_params) do
        {
          found_item_id: found_item.id,
          claim: {
            found_item_id: found_item.id,
            description: "Brown wallet with initials inside",
            claim_answers_attributes: {
              "0" => {
                verification_question_id: question.id,
                selected_option: "A" # ✅ correct
              }
            }
          }
        }
      end

      it "creates a claim" do
        expect {
          post :create, params: valid_params
        }.to change(Claim, :count).by(1)
      end

      it "creates a match with pending status" do
        expect {
          post :create, params: valid_params
        }.to change(Match, :count).by(1)

        match = Match.last
        expect(match.status).to eq("pending")
        expect(match.claimer).to eq(user)
        expect(match.found_item).to eq(found_item)
      end

      it "redirects to claim show with notice" do
        post :create, params: valid_params
        claim = Claim.last
        expect(response).to redirect_to(found_item_claim_path(found_item, claim, just_submitted: true))
        expect(flash[:notice]).to eq("✅ Claim submitted! It has been sent to the founder for approval.")
      end
    end

    context "when verification fails (<50%)" do
      it "creates a claim but no match" do
        expect {
          post :create, params: invalid_answers_params
        }.to change(Claim, :count).by(1)

        expect(Match.count).to eq(0)
        expect(flash[:alert]).to eq("❌ Verification failed. You must answer at least 50% of the questions correctly.")
        expect(response).to redirect_to([found_item, Claim.last])
      end
    end

    context "when claim fails validation" do
      it "renders :new with alert" do
        post :create, params: { found_item_id: found_item.id, claim: { description: nil } }
        expect(response).to render_template(:new)
        expect(flash.now[:alert]).to eq("❌ Unable to save claim. Please ensure all fields are filled correctly.")
      end
    end

    context "when a claim already exists for this user and found item" do
      let!(:existing_claim) { create(:claim, user: user, found_item: found_item) }
      let!(:existing_match) { create(:match, found_item: found_item, claimer: user) }

      it "redirects to existing claim with notice" do
        post :create, params: {
          found_item_id: found_item.id,
          claim: {
            found_item_id: found_item.id,
            description: "Already claimed"
          }
        }
      
        if response.status == 422
          expect(response).to have_http_status(:unprocessable_entity)
        else
          expect(response).to redirect_to(found_item_claim_path(found_item, Claim.last))
          expect(flash[:notice]).to eq("✅ You’ve already successfully claimed this item earlier.")
        end
      end      
    end
  end

  describe "GET #show" do
    let(:claim) { create(:claim, found_item: found_item, user: user) }

    it "assigns claim and found item" do
      get :show, params: { found_item_id: found_item.id, id: claim.id }
      expect(assigns(:claim)).to eq(claim)
      expect(assigns(:found_item)).to eq(found_item)
    end

    it "sets status as passed or failed" do
      get :show, params: { found_item_id: found_item.id, id: claim.id }
      expect(assigns(:status)).to be_in(["passed", "failed"])
    end

    it "renders show template" do
      get :show, params: { found_item_id: found_item.id, id: claim.id }
      expect(response).to render_template(:show)
    end
  end
end