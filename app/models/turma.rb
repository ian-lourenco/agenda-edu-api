class Turma < ApplicationRecord
  belongs_to :school

  has_many :student_turmas, dependent: :destroy
  has_many :students, through: :student_turmas

  validates :name, presence: true
  validates :code, presence: true, uniqueness: { scope: :school_id }
end
