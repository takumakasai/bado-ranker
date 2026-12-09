module Api
  module V1
    module Admin
      class PairsController < BaseController
        before_action :set_pair, only: [:show, :update, :destroy]

        def index
          render json: Pair.order(:rank_position).map { |pair| pair_summary_json(pair) }
        end

        def show
          render json: pair_summary_json(@pair)
        end

        def create
          pair = Pair.new(pair_params)

          ActiveRecord::Base.transaction do
            pair.save!
            assign_members(pair, params[:player_ids]) if params[:player_ids]
          end

          render json: pair_summary_json(pair), status: :created
        end

        def update
          ActiveRecord::Base.transaction do
            @pair.update!(pair_params)
            assign_members(@pair, params[:player_ids]) if params[:player_ids]
          end

          render json: pair_summary_json(@pair.reload)
        end

        def destroy
          @pair.destroy!
          head :no_content
        end

        private

        def set_pair
          @pair = Pair.find(params[:id])
        end

        def assign_members(pair, player_ids)
          pair.pair_memberships.destroy_all
          Array(player_ids).each do |player_id|
            pair.pair_memberships.create!(player_id: player_id)
          end
        end

        def pair_params
          params.permit(:rank_position, :compatibility_score, :wins, :losses)
        end
      end
    end
  end
end
