module Api
  module V1
    class ChallengesController < ApplicationController
      # POST /api/v1/challenges
      def create
        klass = match_type == "doubles" ? Pair : Player

        challenger = klass.find_by(id: params[:challenger_id])
        defender = klass.find_by(id: params[:defender_id])

        if challenger.nil? || defender.nil?
          render json: { errors: ["challenger_idまたはdefender_idが不正です"] }, status: :unprocessable_entity
          return
        end

        result = RankingChallengeService.call(
          match_type: match_type,
          challenger: challenger,
          defender: defender,
          challenger_won: params[:challenger_won]
        )

        if result.success?
          render json: match_json(result.match), status: :created
        else
          render json: { errors: result.errors }, status: :unprocessable_entity
        end
      end

      private

      def match_type
        params[:match_type].to_s
      end
    end
  end
end
