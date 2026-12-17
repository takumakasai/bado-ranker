class Player < ApplicationRecord
  BACKGROUND_THEMES = %w[default forest gold night].freeze
  STAT_COLUMNS = %w[stat_attack stat_defense stat_technique stat_speed stat_stamina stat_mental].freeze

  belongs_to :user

  has_many :player_badges, dependent: :destroy
  has_many :badges, through: :player_badges
  has_many :pair_memberships, dependent: :destroy
  has_many :pairs, through: :pair_memberships
  has_many :quest_submissions, dependent: :destroy
  has_many :reviewed_quest_submissions, class_name: "QuestSubmission", foreign_key: :reviewer_id,
                                         inverse_of: :reviewer, dependent: :nullify

  enum player_type: { attack: 0, defense: 1, allround: 5 }
  enum handedness: { right: 0, left: 1 }
  enum gender: { male: 0, female: 1 }

  validates :name, presence: true
  validates :rank_position, presence: true, uniqueness: true,
                             numericality: { only_integer: true, greater_than: 0 }
  validates :background_theme, inclusion: { in: BACKGROUND_THEMES }

  STAT_COLUMNS.each do |column|
    validates column, numericality: {
      only_integer: true, greater_than_or_equal_to: 1, less_than_or_equal_to: 5
    }
  end

  validates :smash_speed, numericality: {
    only_integer: true, greater_than_or_equal_to: 1, less_than_or_equal_to: 10
  }

  # 本人が設定した代表バッジ (最大3件、featured_position順)
  def featured_badges
    player_badges.where.not(featured_position: nil).order(:featured_position).map(&:badge)
  end

  # ペア相性TOP3
  def top_pairs(limit: 3)
    pairs.order(compatibility_score: :desc).limit(limit)
  end

  # シングルスの試合 (このプレイヤーが challenger または defender)
  def matches
    Match.for_player(id)
  end

  # 直近の試合履歴 (シングルス + 所属ペアのダブルス)
  def recent_matches(limit: 10)
    pair_ids = pairs.pluck(:id)
    pair_ids = [0] if pair_ids.empty? # 空配列でのIN句を避ける

    Match.where(
      "(match_type = :singles AND (challenger_id = :player_id OR defender_id = :player_id)) " \
      "OR (match_type = :doubles AND (challenger_id IN (:pair_ids) OR defender_id IN (:pair_ids)))",
      singles: Match.match_types[:singles],
      doubles: Match.match_types[:doubles],
      player_id: id,
      pair_ids: pair_ids
    ).order(played_at: :desc).limit(limit)
  end

  # シングルスの勝率 (%)
  def win_rate
    all_matches = matches.to_a
    return 0.0 if all_matches.empty?

    won = all_matches.count do |m|
      (m.challenger_id == id && m.challenger_won) || (m.defender_id == id && !m.challenger_won)
    end

    (won.to_f / all_matches.size * 100).round(1)
  end
end
