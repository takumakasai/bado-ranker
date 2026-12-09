class CreatePairMemberships < ActiveRecord::Migration[7.1]
  def change
    create_table :pair_memberships do |t|
      t.references :pair, null: false, foreign_key: true
      t.references :player, null: false, foreign_key: true

      t.timestamps
    end

    add_index :pair_memberships, [:pair_id, :player_id], unique: true
  end
end
