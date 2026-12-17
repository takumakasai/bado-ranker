class AddGenderToPlayers < ActiveRecord::Migration[7.1]
  def change
    add_column :players, :gender, :integer, default: 0, null: false
  end
end
