# frozen_string_literal: true

class CreateDeliveries < ActiveRecord::Migration[8.1]
  def change
    create_table :deliveries do |t|
      t.references :comunicado, null: false, foreign_key: true
      t.references :guardian, null: false, foreign_key: true
      t.datetime :read_at

      t.timestamps
    end

    add_index :deliveries, %i[comunicado_id guardian_id], unique: true
  end
end
