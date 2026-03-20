FactoryBot.define do
  factory :comunicado_recipient do
    comunicado
    association :recipient, factory: :school # rubocop:disable FactoryBot/AssociationStyle
  end
end
