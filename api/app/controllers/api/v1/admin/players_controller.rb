module Api
  module V1
    module Admin
      class PlayersController < BaseController
        before_action :set_player, only: [:show, :update, :destroy]

        def index
          render json: Player.order(:rank_position).map { |player| player_detail_json(player) }
        end

        def show
          render json: player_detail_json(@player)
        end

        def create
          player = Player.new(player_params)
          player.save!
          render json: player_detail_json(player), status: :created
        end

        def update
          @player.update!(player_params)
          render json: player_detail_json(@player.reload)
        end

        def destroy
          @player.destroy!
          head :no_content
        end

        private

        def set_player
          @player = Player.find(params[:id])
        end

        def player_params
          params.permit(
            :user_id, :name, :player_type, :rank_position, :photo_url, :club, :handedness, :gender,
            :favorite_shot, :bio, :background_theme, :smash_speed,
            :stat_attack, :stat_defense, :stat_technique, :stat_speed, :stat_stamina, :stat_mental
          )
        end
      end
    end
  end
end
