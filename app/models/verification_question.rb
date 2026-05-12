class VerificationQuestion < ApplicationRecord
  belongs_to :found_item

  VALID_OPTIONS = %w[A B C D].freeze

  validates :question, :option_a, :option_b, :option_c, :option_d, :correct_option, presence: true
  validates :correct_option, inclusion: { in: VALID_OPTIONS }
end
