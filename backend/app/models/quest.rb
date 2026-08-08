class Quest < ApplicationRecord
  belongs_to :badge

  has_many :quest_submissions, dependent: :destroy

  validates :title, presence: true
end
