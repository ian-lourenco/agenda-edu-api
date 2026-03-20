FactoryBot.define do
  factory :guardian do
    name { FFaker::Name.name }
    sequence(:email) { |n| "guardian#{n}@#{FFaker::Internet.domain_name}" }
    phone { FFaker::PhoneNumber.phone_number }
  end
end
