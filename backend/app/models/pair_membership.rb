class PairMembership < ApplicationRecord
  belongs_to :pair
  belongs_to :player

  validates :player_id, uniqueness: { scope: :pair_id }
end
