module Api
  module V1
    module Admin
      class MatchesController < BaseController
        before_action :set_match, only: [:show, :update, :destroy]

        def index
          render json: Match.recent.map { |match| match_json(match) }
        end

        def show
          render json: match_json(@match)
        end

        def create
          match = Match.new(match_params)
          match.save!
          render json: match_json(match), status: :created
        end

        def update
          @match.update!(match_params)
          render json: match_json(@match)
        end

        def destroy
          @match.destroy!
          head :no_content
        end

        private

        def set_match
          @match = Match.find(params[:id])
        end

        def match_params
          params.permit(
            :match_type, :challenger_id, :defender_id, :challenger_won,
            :challenger_rank_before, :defender_rank_before, :played_at
          )
        end
      end
    end
  end
end
