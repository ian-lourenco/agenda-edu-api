class CreateGuardians < ActiveRecord::Migration[8.1]
  def change
    create_table :guardians do |t|
      t.string :name, null: false
      t.string :email
      t.string :phone

      t.timestamps
    end

    add_index :guardians, :email, unique: true
  end
end
