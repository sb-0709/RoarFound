# spec/factories/notifications.rb
FactoryBot.define do
  factory :notification do
    association :user
    action { "approved" }
    association :notifiable, factory: :match
    read { false }
    message { "Your claim was approved" }

    trait :read do
      read { true }
    end

    trait :unread do
      read { false }
    end

    trait :for_lost_item do
      association :notifiable, factory: :lost_item
      action { "matched" }
      message { "A potential match was found for your lost item" }
    end

    trait :for_found_item do
      association :notifiable, factory: :found_item
      action { "claimed" }
      message { "Someone claimed your found item" }
    end
  end
end
