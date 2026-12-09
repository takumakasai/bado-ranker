module Api
  module V1
    class RankingsController < ApplicationController
      # GET /api/v1/rankings/singles
      def singles
        players = Player.includes(player_badges: :badge).order(:rank_position)
        render json: players.map { |player| player_summary_json(player) }
      end

      # GET /api/v1/rankings/doubles
      def doubles
        pairs = Pair.includes(:players).order(:rank_position)
        render json: pairs.map { |pair| pair_summary_json(pair) }
      end
    end
  end
end
