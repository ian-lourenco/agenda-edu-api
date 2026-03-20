FactoryBot.define do
  factory :school do
    name { FFaker::Company.name }
    sequence(:code) { |n| "SCH#{n.to_s.rjust(4, '0')}" }
  end
end
