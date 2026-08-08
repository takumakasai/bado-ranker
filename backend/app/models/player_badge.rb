class PlayerBadge < ApplicationRecord
  belongs_to :player
  belongs_to :badge

  validates :badge_id, uniqueness: { scope: :player_id }
  validates :featured_position, inclusion: { in: 1..3 }, allow_nil: true
  validates :featured_position, uniqueness: { scope: :player_id }, allow_nil: true
end
