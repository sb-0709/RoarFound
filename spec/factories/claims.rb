FactoryBot.define do
  factory :claim do
    user { nil }
    found_item { nil }
    description { "MyText" }
    verified { false }
  end
end
