require 'rails_helper'

RSpec.describe Claim, type: :model do
  let(:user) { create(:user) }
  let(:found_item) { create(:found_item, user: user) }
  let(:claim) { create(:claim, user: user, found_item: found_item) }
  let(:question) do
    create(:verification_question,
           found_item: found_item,
           correct_option: "A")
  end

  describe "associations" do
    it { should belong_to(:user) }
    it { should belong_to(:found_item) }
    it { should have_many(:claim_answers).dependent(:destroy) }
  end

  describe "validations" do
    it { should validate_presence_of(:description) }
  end

  describe "#passed_verification?" do
    it "returns true when at least 50% of answers are correct" do
      claim = create(:claim, user: user, found_item: found_item)
      create(:claim_answer, claim: claim,
                            verification_question: question,
                            selected_option: "A") # correct
      expect(claim.passed_verification?).to be true
    end

    it "returns false when less than 50% are correct" do
      claim = create(:claim, user: user, found_item: found_item)
      create(:claim_answer, claim: claim,
                            verification_question: question,
                            selected_option: "B") # wrong
      expect(claim.passed_verification?).to be false
    end
  end

  describe "#correct_answer_count" do
    it "counts only correct answers" do
      claim = create(:claim, user: user, found_item: found_item)
      create(:claim_answer, claim: claim, verification_question: question, selected_option: "A") # correct
      create(:claim_answer, claim: claim, verification_question: question, selected_option: "B") # wrong
      expect(claim.correct_answer_count).to eq(1)
    end
  end
end
