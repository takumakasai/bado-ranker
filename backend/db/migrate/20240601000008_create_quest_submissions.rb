class CreateQuestSubmissions < ActiveRecord::Migration[7.1]
  def change
    create_table :quest_submissions do |t|
      t.references :quest, null: false, foreign_key: true
      t.references :player, null: false, foreign_key: true
      t.references :reviewer, foreign_key: { to_table: :players }
      t.string :evidence_url
      t.integer :status, null: false, default: 0

      t.timestamps
    end

    add_index :quest_submissions, [:quest_id, :player_id, :status]
  end
end
