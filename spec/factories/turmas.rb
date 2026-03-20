FactoryBot.define do
  factory :turma do
    school
    name { FFaker::Lorem.word.capitalize }
    sequence(:code) { |n| "TUR#{n.to_s.rjust(4, '0')}" }
  end
end
