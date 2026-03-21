class School < ApplicationRecord
  has_many :turmas, dependent: :destroy
  has_many :comunicados, dependent: :destroy
  has_many :student_turmas, through: :turmas
  has_many :students, through: :student_turmas
  has_many :student_guardians, through: :students
  has_many :guardians, through: :student_guardians

  validates :name, presence: true
  validates :code, presence: true, uniqueness: true
end
