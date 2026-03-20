FactoryBot.define do
  factory :student do
    name { FFaker::Name.name }
    sequence(:email) { |n| "student#{n}@#{FFaker::Internet.domain_name}" }
    phone { FFaker::PhoneNumber.phone_number }
  end
end
