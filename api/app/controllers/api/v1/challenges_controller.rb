module Api
  module V1
    class ChallengesController < ApplicationController
      before_action :set_challenge, only: [:accept, :reject, :report_result, :confirm_result, :deny_result, :acknowledge, :cancel]

      # GET /api/v1/challenges/mine
      def mine
        challenger_scope = as_challenger_scope
        defender_scope = as_defender_scope

        as_challenger = challenger_scope.where(status: [:invited, :accepted, :result_reported, :result_denied])
                                         .or(challenger_scope.where(status: :rejected, challenger_acknowledged: false))
                                         .order(updated_at: :desc)
        as_defender = defender_scope.where(status: [:invited, :result_reported]).order(updated_at: :desc)

        render json: {
          as_challenger: as_challenger.map { |c| challenge_json(c) },
          as_defender: as_defender.map { |c| challenge_json(c) }
        }
      end

      # POST /api/v1/challenges
      def create
        klass = match_type == "doubles" ? Pair : Player

        challenger = klass.find_by(id: params[:challenger_id])
        defender = klass.find_by(id: params[:defender_id])

        if challenger.nil? || defender.nil?
          render json: { errors: ["challenger_idまたはdefender_idが不正です"] }, status: :unprocessable_entity
          return
        end

        raise AuthorizationError, "自分（または所属ペア）以外からは挑戦できません" unless controls?(challenger)

        if challenger.rank_position <= defender.rank_position
          render json: { errors: ["下位ランクから上位ランクへのみチャレンジできます"] }, status: :unprocessable_entity
          return
        end

        if entity_has_active_challenge?(challenger) || entity_has_active_challenge?(defender)
          render json: { errors: ["すでに進行中のチャレンジがあります"] }, status: :unprocessable_entity
          return
        end

        challenge = Challenge.create!(
          match_type: match_type,
          challenger_id: challenger.id,
          defender_id: defender.id,
          status: :invited
        )
        render json: challenge_json(challenge), status: :created
      end

      # PATCH /api/v1/challenges/:id/accept
      def accept
        authorize_defender!
        ensure_status!(:invited)
        @challenge.update!(status: :accepted)
        render json: challenge_json(@challenge)
      end

      # PATCH /api/v1/challenges/:id/reject
      def reject
        authorize_defender!
        ensure_status!(:invited)
        @challenge.update!(status: :rejected)
        render json: challenge_json(@challenge)
      end

      # PATCH /api/v1/challenges/:id/report_result
      def report_result
        authorize_challenger!
        ensure_status!(:accepted, :result_denied)
        @challenge.update!(
          status: :result_reported,
          challenger_won: ActiveModel::Type::Boolean.new.cast(params[:challenger_won])
        )
        render json: challenge_json(@challenge)
      end

      # PATCH /api/v1/challenges/:id/confirm_result
      def confirm_result
        authorize_defender!
        ensure_status!(:result_reported)

        result = RankingChallengeService.call(
          match_type: @challenge.match_type,
          challenger: @challenge.challenger,
          defender: @challenge.defender,
          challenger_won: @challenge.challenger_won,
          played_at: Time.current
        )

        if result.success?
          @challenge.update!(status: :completed)
          render json: challenge_json(@challenge)
        else
          render json: { errors: result.errors }, status: :unprocessable_entity
        end
      end

      # PATCH /api/v1/challenges/:id/deny_result
      def deny_result
        authorize_defender!
        ensure_status!(:result_reported)
        @challenge.update!(status: :result_denied)
        render json: challenge_json(@challenge)
      end

      # PATCH /api/v1/challenges/:id/acknowledge
      def acknowledge
        authorize_challenger!
        ensure_status!(:rejected)
        @challenge.update!(challenger_acknowledged: true)
        head :no_content
      end

      # PATCH /api/v1/challenges/:id/cancel
      def cancel
        authorize_challenger!
        ensure_status!(:invited)
        @challenge.destroy!
        head :no_content
      end

      private

      def set_challenge
        @challenge = Challenge.find(params[:id])
      end

      def match_type
        params[:match_type].to_s
      end

      def my_pair_ids
        current_player&.pairs&.pluck(:id) || []
      end

      def controls?(entity)
        if entity.is_a?(Pair)
          current_player.present? && my_pair_ids.include?(entity.id)
        else
          current_player&.id == entity.id
        end
      end

      def my_entity_ids_for(challenge)
        challenge.singles? ? [current_player&.id].compact : my_pair_ids
      end

      def authorize_challenger!
        raise AuthorizationError, "この操作はチャレンジの挑戦者のみ可能です" unless my_entity_ids_for(@challenge).include?(@challenge.challenger_id)
      end

      def authorize_defender!
        raise AuthorizationError, "この操作は対戦相手のみ可能です" unless my_entity_ids_for(@challenge).include?(@challenge.defender_id)
      end

      def ensure_status!(*allowed)
        allowed_strings = allowed.map(&:to_s)
        raise ValidationError, "このチャレンジは現在その操作を行えない状態です" unless allowed_strings.include?(@challenge.status)
      end

      def entity_has_active_challenge?(entity)
        entity_match_type = entity.is_a?(Pair) ? :doubles : :singles
        Challenge.active
                 .where(match_type: entity_match_type)
                 .where("challenger_id = :id OR defender_id = :id", id: entity.id)
                 .exists?
      end

      def as_challenger_scope
        Challenge.where(
          "(match_type = :singles AND challenger_id = :player_id) OR (match_type = :doubles AND challenger_id IN (:pair_ids))",
          singles: Challenge.match_types[:singles],
          doubles: Challenge.match_types[:doubles],
          player_id: current_player&.id || 0,
          pair_ids: my_pair_ids.presence || [0]
        )
      end

      def as_defender_scope
        Challenge.where(
          "(match_type = :singles AND defender_id = :player_id) OR (match_type = :doubles AND defender_id IN (:pair_ids))",
          singles: Challenge.match_types[:singles],
          doubles: Challenge.match_types[:doubles],
          player_id: current_player&.id || 0,
          pair_ids: my_pair_ids.presence || [0]
        )
      end
    end
  end
end
