class CreateTurmas < ActiveRecord::Migration[8.1]
  def change
    create_table :turmas do |t|
      t.references :school, null: false, foreign_key: true
      t.string :name, null: false
      t.string :code, null: false

      t.timestamps
    end

    add_index :turmas, %i[school_id code], unique: true
  end
end
