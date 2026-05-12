require 'rails_helper'

RSpec.describe VerificationQuestion, type: :model do
  let(:found_item) { create(:found_item) }

  describe "associations" do
    it { should belong_to(:found_item) }
  end

  describe "validations" do
    it { should validate_presence_of(:question) }
    it { should validate_presence_of(:option_a) }
    it { should validate_presence_of(:option_b) }
    it { should validate_presence_of(:option_c) }
    it { should validate_presence_of(:option_d) }

    it "validates inclusion of correct_option in A–D" do
      valid_question = build(:verification_question,
                             found_item: found_item,
                             correct_option: "A")
      expect(valid_question).to be_valid

      invalid_question = build(:verification_question,
                               found_item: found_item,
                               correct_option: "Z")
      expect(invalid_question).not_to be_valid
      expect(invalid_question.errors[:correct_option]).to include("is not included in the list")
    end
  end

  describe "factory" do
    it "creates a valid verification question" do
      question = create(:verification_question, found_item: found_item, correct_option: "A")
      expect(question).to be_valid
      expect(question.question).to be_present
    end
  end
end
