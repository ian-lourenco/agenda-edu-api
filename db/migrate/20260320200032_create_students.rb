class CreateStudents < ActiveRecord::Migration[8.1]
  def change
    create_table :students do |t|
      t.string :name, null: false
      t.string :email
      t.string :phone

      t.timestamps
    end

    add_index :students, :email, unique: true
  end
end
