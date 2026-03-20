class CreateStudentTurmas < ActiveRecord::Migration[8.1]
  def change
    create_table :student_turmas do |t|
      t.references :student, null: false, foreign_key: true
      t.references :turma, null: false, foreign_key: true

      t.timestamps
    end

    add_index :student_turmas, %i[student_id turma_id], unique: true
  end
end
