require 'rails_helper'

RSpec.describe ClaimAnswer, type: :model do
  let(:user) { create(:user) }
  let(:found_item) { create(:found_item, user: user) }
  let(:claim) { create(:claim, user: user, found_item: found_item) }
  let(:question) { create(:verification_question, found_item: found_item, correct_option: "A") }

  it "is valid with valid attributes" do
    answer = described_class.new(
      claim: claim,
      verification_question: question,
      selected_option: "A"
    )
    expect(answer).to be_valid
  end

  it "marks correct answer when selected_option matches correct_option" do
    answer = described_class.create!(
      claim: claim,
      verification_question: question,
      selected_option: "A"
    )
    expect(answer.correct).to be true
  end

  it "marks incorrect answer when selected_option does not match correct_option" do
    answer = described_class.create!(
      claim: claim,
      verification_question: question,
      selected_option: "B"
    )
    expect(answer.correct).to be false
  end
end
