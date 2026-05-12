# spec/factories/verification_questions.rb
FactoryBot.define do
  factory :verification_question do
    association :found_item
    question { "What color is the wallet?" }
    option_a { "Brown" }
    option_b { "Black" }
    option_c { "Blue" }
    option_d { "Red" }
    correct_option { "A" }
  end
end
