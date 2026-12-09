class CreateChallenges < ActiveRecord::Migration[7.1]
  def change
    create_table :challenges do |t|
      t.integer :match_type, null: false, default: 0
      t.integer :challenger_id, null: false
      t.integer :defender_id, null: false
      t.integer :status, null: false, default: 0
      t.boolean :challenger_won
      t.boolean :challenger_acknowledged, null: false, default: false

      t.timestamps
    end

    add_index :challenges, [:match_type, :status]
    add_index :challenges, :challenger_id
    add_index :challenges, :defender_id
  end
end
