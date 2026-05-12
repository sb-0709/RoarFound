# spec/factories/matches.rb
FactoryBot.define do
  factory :match do
    association :found_item
    association :lost_item, factory: :lost_item
    association :claimer, factory: :user
    similarity_score { 0.75 }
    status { "pending" }

    trait :approved do
      status { "approved" }
    end

    trait :rejected do
      status { "rejected" }
    end

    trait :matched do
      status { "matched" }
    end

    trait :claimed do
      status { "claimed" }
    end

    trait :high_similarity do
      similarity_score { 0.85 }
    end

    trait :low_similarity do
      similarity_score { 0.40 }
    end

    trait :without_lost_item do
      lost_item { nil }
    end

    trait :without_claimer do
      claimer { nil }
    end
  end
end
