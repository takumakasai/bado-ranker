class CreatePlayers < ActiveRecord::Migration[7.1]
  def change
    create_table :players do |t|
      t.references :user, null: false, foreign_key: true
      t.string :name, null: false
      t.integer :player_type, null: false, default: 0
      t.integer :rank_position, null: false
      t.string :photo_url
      t.string :club
      t.integer :handedness, null: false, default: 0
      t.string :favorite_shot
      t.text :bio
      t.string :background_theme, null: false, default: "default"
      t.integer :stat_attack, null: false, default: 50
      t.integer :stat_defense, null: false, default: 50
      t.integer :stat_technique, null: false, default: 50
      t.integer :stat_speed, null: false, default: 50
      t.integer :stat_stamina, null: false, default: 50
      t.integer :stat_mental, null: false, default: 50

      t.timestamps
    end

    add_index :players, :rank_position, unique: true
  end
end
