class CreateComunicadoRecipients < ActiveRecord::Migration[8.1]
  def change
    create_table :comunicado_recipients do |t|
      t.references :comunicado, null: false, foreign_key: true
      t.string :recipient_type, null: false
      t.bigint :recipient_id, null: false

      t.timestamps
    end

    add_index :comunicado_recipients, %i[comunicado_id recipient_type recipient_id], unique: true,
                                                                                     name: :idx_comunicado_recipients_unique
    add_index :comunicado_recipients, %i[recipient_type recipient_id]
  end
end
