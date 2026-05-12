require 'rails_helper'

RSpec.describe ClaimAnswer, type: :model do
  let(:user) { create(:user) }
  let(:found_item) { create(:found_item, user: user) }
  let(:claim) { create(:claim, user: user, found_item: found_item) }
  let(:question) do 
    create(:verification_question,
           found_item: found_item,
           correct_option: "A")
  end

  it "is valid with valid attributes" do
    answer = ClaimAnswer.new(claim: claim,
                             verification_question: question,
                             selected_option: "A")
    expect(answer).to be_valid
  end

  it "marks correctness automatically before save" do
    answer = ClaimAnswer.create!(claim: claim,
                                 verification_question: question,
                                 selected_option: "A")
    expect(answer.correct).to be true
  end
end