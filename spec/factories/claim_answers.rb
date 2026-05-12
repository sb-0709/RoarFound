FactoryBot.define do
  factory :claim_answer do
    claim { nil }
    verification_question { nil }
    selected_option { "MyString" }
    correct { false }
  end
end
