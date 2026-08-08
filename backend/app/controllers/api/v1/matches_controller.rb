module Api
  module V1
    class MatchesController < ApplicationController
      # GET /api/v1/matches?player_id=&pair_id=
      def index
        scope = Match.recent
        scope = scope.for_player(params[:player_id]) if params[:player_id].present?
        scope = scope.for_pair(params[:pair_id]) if params[:pair_id].present?

        render json: scope.map { |match| match_json(match) }
      end
    end
  end
end
