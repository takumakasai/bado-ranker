class AddSmashSpeedToPlayers < ActiveRecord::Migration[7.1]
  def change
    add_column :players, :smash_speed, :integer, default: 5, null: false
  end
end
