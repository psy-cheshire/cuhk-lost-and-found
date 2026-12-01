FactoryBot.define do
  factory :zone do
    sequence(:name) { |n| "Campus Zone #{n}" }
  end

  factory :facility do
    association :zone
    sequence(:name) { |n| "Facility #{n}" }
  end

  factory :user do
    sequence(:name) { |n| "Student #{n}" }
    sequence(:email) { |n| "student#{n}@student.cuhk.edu.hk" }
    password { "DemoPass123!" }
    password_confirmation { "DemoPass123!" }
    role { "user" }

    factory :staff_user do
      sequence(:name) { |n| "Staff #{n}" }
      sequence(:email) { |n| "staff#{n}@facility.cuhk.edu.hk" }
      role { "staff" }
      association :facility
    end
  end

  factory :item do
    association :facility
    sequence(:reference_code) { |n| "TEST-ITEM-#{n}" }
    sequence(:title) { |n| "Found item #{n}" }
    category { "Electronics" }
    description { "Synthetic internal description" }
    found_at { 2.days.ago }
    expires_at { found_at + 60.days }
    status { "available" }
  end

  factory :claim do
    association :item
    association :user
    contact_information { "claimant@student.cuhk.edu.hk (fictional)" }
    ownership_evidence { "Fictional ownership detail" }
    status { "pending" }
  end
end
