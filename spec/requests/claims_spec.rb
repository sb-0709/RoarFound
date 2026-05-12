# spec/requests/claims_spec.rb
require 'rails_helper'

RSpec.describe "Claims", type: :request do
  let(:user) { create(:user) }
  let(:found_item) { create(:found_item, user: user) }

  before do
    # Simulate login
    allow_any_instance_of(ApplicationController).to receive(:current_user).and_return(user)
  end

  describe "GET /new" do
    it "returns http success" do
      get new_found_item_claim_path(found_item)
      expect(response).to have_http_status(:success)
    end
  end

  describe "POST /create" do
    it "creates a claim successfully" do
      post found_item_claims_path(found_item), params: {
        claim: {
          description: "Brown wallet with initials inside",
          found_item_id: found_item.id
        }
      }
      expect(response).to have_http_status(302) # redirect after creation
      expect(response).to redirect_to(found_item_claim_path(found_item, Claim.last, just_submitted: true))
    end
  end

  describe "GET /show" do
    it "returns http success" do
      claim = create(:claim, user: user, found_item: found_item)
      get found_item_claim_path(found_item, claim)
      expect(response).to have_http_status(:success)
    end
  end
end
