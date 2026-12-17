class ChangePlayerStatsToFiveScale < ActiveRecord::Migration[7.1]
  STAT_COLUMNS = %w[stat_attack stat_defense stat_technique stat_speed stat_stamina stat_mental].freeze

  def up
    STAT_COLUMNS.each do |column|
      execute <<~SQL
        UPDATE players SET #{column} = CASE
          WHEN #{column} > 80 THEN 5
          WHEN #{column} > 60 THEN 4
          WHEN #{column} > 40 THEN 3
          WHEN #{column} > 20 THEN 2
          ELSE 1
        END
      SQL
      change_column_default :players, column, from: 50, to: 3
    end
  end

  def down
    STAT_COLUMNS.each do |column|
      change_column_default :players, column, from: 3, to: 50
      execute "UPDATE players SET #{column} = #{column} * 20"
    end
  end
end
