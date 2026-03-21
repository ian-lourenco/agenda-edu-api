class Guardian < ApplicationRecord
  has_many :student_guardians, dependent: :destroy
  has_many :students, through: :student_guardians
  has_many :deliveries, dependent: :destroy

  validates :name, presence: true
  validates :email, uniqueness: true, allow_nil: true
end
