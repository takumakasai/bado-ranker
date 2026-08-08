class CreateMatches < ActiveRecord::Migration[7.1]
  def change
    create_table :matches do |t|
      t.integer :match_type, null: false, default: 0
      t.bigint :challenger_id, null: false
      t.bigint :defender_id, null: false
      t.boolean :challenger_won, null: false
      t.integer :challenger_rank_before, null: false
      t.integer :defender_rank_before, null: false
      t.datetime :played_at, null: false

      t.timestamps
    end

    # challenger_id / defender_id は match_type によって players か pairs
    # を指すため、単一テーブルへの外部キー制約は付けない。
    add_index :matches, [:match_type, :challenger_id]
    add_index :matches, [:match_type, :defender_id]
    add_index :matches, :played_at
  end
end
