class QuestSubmission < ApplicationRecord
  belongs_to :quest
  belongs_to :player
  belongs_to :reviewer, class_name: "Player", inverse_of: :reviewed_quest_submissions, optional: true

  enum status: { pending: 0, approved: 1, rejected: 2 }

  validate :no_duplicate_pending_submission, on: :create
  validate :badge_not_already_owned, on: :create

  private

  # 同一クエストへの pending 重複提出は不可
  def no_duplicate_pending_submission
    return unless quest_id && player_id

    if QuestSubmission.where(quest_id: quest_id, player_id: player_id, status: :pending).exists?
      errors.add(:base, "このクエストへの提出はレビュー待ちです")
    end
  end

  # 既にバッジ保持済みなら提出不可
  def badge_not_already_owned
    return unless quest&.badge_id && player_id

    if PlayerBadge.exists?(player_id: player_id, badge_id: quest.badge_id)
      errors.add(:base, "既にこのクエストのバッジを獲得済みです")
    end
  end
end
