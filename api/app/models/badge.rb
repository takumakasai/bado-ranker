class Badge < ApplicationRecord
  has_many :player_badges, dependent: :destroy
  has_many :players, through: :player_badges
  has_many :quests, dependent: :restrict_with_error

  validates :name, presence: true, uniqueness: true
  validates :icon, presence: true
end
