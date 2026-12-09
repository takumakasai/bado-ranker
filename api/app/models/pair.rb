class Pair < ApplicationRecord
  has_many :pair_memberships, dependent: :destroy
  has_many :players, through: :pair_memberships

  validates :rank_position, presence: true, uniqueness: true,
                             numericality: { only_integer: true, greater_than: 0 }
  validates :compatibility_score, numericality: {
    only_integer: true, greater_than_or_equal_to: 0, less_than_or_equal_to: 100
  }
  validates :wins, :losses, numericality: { only_integer: true, greater_than_or_equal_to: 0 }

  # メンバー名を連結したペア名 (例: "山田太郎 / 鈴木花子")
  def name
    players.order(:id).pluck(:name).join(" / ")
  end

  # ダブルスの勝率 (%)
  def win_rate
    total = wins + losses
    return 0.0 if total.zero?

    (wins.to_f / total * 100).round(1)
  end

  def matches
    Match.for_pair(id)
  end
end
