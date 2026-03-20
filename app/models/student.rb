class Student < ApplicationRecord
  has_many :student_turmas, dependent: :destroy
  has_many :turmas, through: :student_turmas

  has_many :student_guardians, dependent: :destroy
  has_many :guardians, through: :student_guardians

  validates :name, presence: true
  validates :email, uniqueness: true, allow_nil: true
end
