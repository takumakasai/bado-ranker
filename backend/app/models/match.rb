class Match < ApplicationRecord
  enum match_type: { singles: 0, doubles: 1 }

  validates :challenger_id, :defender_id, presence: true
  validates :challenger_won, inclusion: { in: [true, false] }
  validates :challenger_rank_before, :defender_rank_before, presence: true
  validates :played_at, presence: true

  scope :recent, -> { order(played_at: :desc) }
  scope :for_player, ->(player_id) { singles.where("challenger_id = :id OR defender_id = :id", id: player_id) }
  scope :for_pair, ->(pair_id) { doubles.where("challenger_id = :id OR defender_id = :id", id: pair_id) }

  # match_type に応じて challenger_id / defender_id が指すクラス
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
