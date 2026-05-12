class ClaimAnswer < ApplicationRecord
  belongs_to :claim
  belongs_to :verification_question

  validates :selected_option, presence: true
  validates :verification_question_id, presence: true

  # Automatically set whether the answer is correct
  before_save :mark_correctness

  private

  def mark_correctness
    # Compare user's selected option with correct option
    self.correct = (selected_option == verification_question.correct_option)
  end
end
