class CreatePlayerBadges < ActiveRecord::Migration[7.1]
  def change
    create_table :player_badges do |t|
      t.references :player, null: false, foreign_key: true
      t.references :badge, null: false, foreign_key: true
      t.integer :featured_position

      t.timestamps
    end

    add_index :player_badges, [:player_id, :badge_id], unique: true
  end
end
