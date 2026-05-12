class Claim < ApplicationRecord
  belongs_to :user
  belongs_to :found_item

  has_many :claim_answers, dependent: :destroy
  accepts_nested_attributes_for :claim_answers

  validates :description, presence: true

  # Count how many answers are correct
  def correct_answer_count
    claim_answers.where(correct: true).count
  end

  # Check if passed verification (>50% correct)
  def passed_verification?
    # auto-pass if the found item has no verification questions
    return true if found_item.verification_questions.empty?
  
    total = claim_answers.count
    return false if total.zero? # safeguard if something went wrong
  
    correct_answer_count >= total / 2.0
  end  
end
