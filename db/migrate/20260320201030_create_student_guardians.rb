class CreateStudentGuardians < ActiveRecord::Migration[8.1]
  def change
    create_table :student_guardians do |t|
      t.references :student, null: false, foreign_key: true
      t.references :guardian, null: false, foreign_key: true

      t.timestamps
    end

    add_index :student_guardians, %i[student_id guardian_id], unique: true
  end
end
