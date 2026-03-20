class ComunicadoRecipient < ApplicationRecord
  RECIPIENT_TYPES = %w[School Turma Student].freeze

  belongs_to :comunicado
  belongs_to :recipient, polymorphic: true

  validates :recipient_type, inclusion: { in: RECIPIENT_TYPES }
end
