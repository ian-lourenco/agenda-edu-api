class CreateComunicados < ActiveRecord::Migration[8.1]
  def change
    create_table :comunicados do |t|
      t.references :school, null: false, foreign_key: true
      t.string :title, null: false
      t.text :content, null: false
      t.integer :status, null: false, default: 0

      t.timestamps
    end

    add_index :comunicados, %i[school_id status]
  end
end
