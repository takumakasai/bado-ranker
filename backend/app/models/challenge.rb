# ランキングチャレンジの承認制フロー (招待 -> 承諾/拒否 -> 結果報告 -> 結果承認/否認)
class Challenge < ApplicationRecord
  enum match_type: { singles: 0, doubles: 1 }
  enum status: {
    invited: 0,
    accepted: 1,
    rejected: 2,
    result_reported: 3,
    result_denied: 4,
    completed: 5
  }

  validates :challenger_id, :defender_id, presence: true

  scope :active, -> { where(status: [:invited, :accepted, :result_reported, :result_denied]) }

  # match_type に応じて challenger_id / defender_id が指すクラス (Matchと同じパターン)
  def participant_class
    singles? ? Player : Pair
  end

  def challenger
    participant_class.find_by(id: challenger_id)
  end

  def defender
    participant_class.find_by(id: defender_id)
  end
end
