class RestrictPlayerTypesToThree < ActiveRecord::Migration[7.1]
  # 旧enum: attack:0 / defense:1 / control:2 / technique:3 / speed:4 / allround:5
  def up
    execute "UPDATE players SET player_type = 5 WHERE player_type IN (2, 3, 4)"
  end

  def down
    # 元のタイプへは復元できないため、何もしない
  end
end
