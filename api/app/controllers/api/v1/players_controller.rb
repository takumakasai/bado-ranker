module Api
  module V1
    class PlayersController < ApplicationController
      before_action :set_player, only: [:show, :update]

      # GET /api/v1/players/:id
      def show
        render json: player_detail_json(@player)
      end

      # PATCH /api/v1/players/:id
      def update
        authorize_owner_or_admin!

        ActiveRecord::Base.transaction do
          assign_featured_badges(params[:featured_badge_ids]) if params.key?(:featured_badge_ids)
          @player.update!(player_params)
        end

        render json: player_detail_json(@player.reload)
      end

      private

      def set_player
        @player = Player.find(params[:id])
      end

      def authorize_owner_or_admin!
        return if current_player&.id == @player.id || current_user.admin?

        raise AuthorizationError, "本人または管理者のみ更新できます"
      end

      def assign_featured_badges(badge_ids)
        badge_ids = Array(badge_ids).map(&:to_i).uniq.first(3)

        owned_badge_ids = @player.badges.where(id: badge_ids).pluck(:id)
        if owned_badge_ids.sort != badge_ids.sort
          raise ValidationError, "保持していないバッジは代表バッジに設定できません"
        end

        @player.player_badges.update_all(featured_position: nil)
        badge_ids.each_with_index do |badge_id, index|
          @player.player_badges.find_by!(badge_id: badge_id).update!(featured_position: index + 1)
        end
      end

      def player_params
        params.permit(
          :name, :photo_url, :club, :handedness, :gender, :favorite_shot, :bio, :background_theme,
          :smash_speed,
          :stat_attack, :stat_defense, :stat_technique, :stat_speed, :stat_stamina, :stat_mental
        )
      end
    end
  end
end
