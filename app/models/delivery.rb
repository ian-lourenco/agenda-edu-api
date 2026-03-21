# frozen_string_literal: true

class Delivery < ApplicationRecord
  belongs_to :comunicado
  belongs_to :guardian

  validates :guardian_id, uniqueness: { scope: :comunicado_id }

  scope :read, -> { where.not(read_at: nil) }
  scope :unread, -> { where(read_at: nil) }
end
