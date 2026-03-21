class Comunicado < ApplicationRecord
  belongs_to :school

  has_many :comunicado_recipients, dependent: :destroy
  has_many :deliveries, dependent: :destroy
  has_one_attached :attachment

  enum :status, { draft: 0, sent: 1 }

  validates :title, presence: true
  validates :content, presence: true
end
