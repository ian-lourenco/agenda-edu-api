class StudentTurma < ApplicationRecord
  belongs_to :student
  belongs_to :turma

  validates :student_id, uniqueness: { scope: :turma_id }
end
