module Api
  module V1
    class QuestSubmissionsController < ApplicationController
      before_action :set_submission, only: [:approve, :reject]

      # POST /api/v1/quests/:quest_id/submissions
      def create
        quest = Quest.find(params[:quest_id])

        submission = quest.quest_submissions.new(
          player: current_player,
          evidence_url: params[:evidence_url],
          status: :pending
        )
        submission.save!

        render json: quest_submission_json(submission), status: :created
      end

      # GET /api/v1/quest_submissions/reviewable
      # 自分が承認者になれる (＝そのクエストのバッジを既に保持している) pending 一覧
      def reviewable
        owned_badge_ids = current_player.badges.pluck(:id)

        submissions = QuestSubmission.includes(:quest, :player)
                                      .joins(:quest)
                                      .where(status: :pending, quests: { badge_id: owned_badge_ids })
                                      .where.not(player_id: current_player.id)
                                      .order(created_at: :asc)

        render json: submissions.map { |submission| quest_submission_json(submission) }
      end

      # PATCH /api/v1/quest_submissions/:id/approve
      def approve
        authorize_reviewer!

        ActiveRecord::Base.transaction do
          @submission.update!(status: :approved, reviewer: current_player)
          PlayerBadge.find_or_create_by!(player_id: @submission.player_id, badge_id: @submission.quest.badge_id)
        end

        render json: quest_submission_json(@submission)
      end

      # PATCH /api/v1/quest_submissions/:id/reject
      def reject
        authorize_reviewer!

        @submission.update!(status: :rejected, reviewer: current_player)
        render json: quest_submission_json(@submission)
      end

      private

      def set_submission
        @submission = QuestSubmission.find(params[:id])
      end

      def authorize_reviewer!
        unless current_user.admin? || current_player.badges.exists?(id: @submission.quest.badge_id)
          raise AuthorizationError, "このクエストのバッジ保持者のみ承認・却下できます"
        end

        raise ValidationError, "この提出は既にレビュー済みです" unless @submission.pending?
      end
    end
  end
end
