class CreatePairs < ActiveRecord::Migration[7.1]
  def change
    create_table :pairs do |t|
      t.integer :rank_position, null: false
      t.integer :compatibility_score, null: false, default: 50
      t.integer :wins, null: false, default: 0
      t.integer :losses, null: false, default: 0

      t.timestamps
    end

    add_index :pairs, :rank_position, unique: true
  end
end
