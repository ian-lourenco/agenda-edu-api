# frozen_string_literal: true

FactoryBot.define do
  factory :delivery do
    comunicado
    guardian
    read_at { nil }
  end
end
