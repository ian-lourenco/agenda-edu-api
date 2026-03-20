FactoryBot.define do
  factory :comunicado do
    school
    title { FFaker::Lorem.sentence }
    content { FFaker::Lorem.paragraph }
    status { :draft }
  end
end
