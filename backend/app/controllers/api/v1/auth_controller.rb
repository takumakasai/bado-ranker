module Api
  module V1
    class AuthController < ApplicationController
      skip_before_action :authenticate_request, only: [:register, :login]

      # POST /api/v1/auth/register
      def register
        user = User.new(
          email: register_params[:email],
          password: register_params[:password],
          role: :player
        )
        player = user.build_player(
          name: register_params[:name],
          player_type: register_params[:player_type],
          rank_position: next_rank_position
        )

        # has_one の autosave だと子の詳細なバリデーションエラーが
        # 親に "is invalid" としてしか反映されないため、個別にチェックする。
        user_valid = user.valid?
        player_valid = player.valid?

        unless user_valid && player_valid
          errors = (user.errors.full_messages + player.errors.full_messages).uniq
          render json: { errors: errors }, status: :unprocessable_entity
          return
        end

        user.save!

        render json: {
          token: JsonWebToken.encode(user_id: user.id, role: user.role),
          user: user_json(user),
          player: player_detail_json(user.player)
        }, status: :created
      end

      # POST /api/v1/auth/login
      def login
        user = User.find_by(email: login_params[:email].to_s.downcase.strip)

        if user&.authenticate(login_params[:password])
          render json: {
            token: JsonWebToken.encode(user_id: user.id, role: user.role),
            user: user_json(user),
            player: user.player && player_detail_json(user.player)
          }
        else
          render json: { errors: ["メールアドレスまたはパスワードが正しくありません"] }, status: :unauthorized
        end
      end

      # GET /api/v1/auth/me
      def me
        render json: {
          user: user_json(current_user),
          player: current_player && player_detail_json(current_player)
        }
      end

      private

      def next_rank_position
        (Player.maximum(:rank_position) || 0) + 1
      end

      def register_params
        params.permit(:email, :password, :name, :player_type)
      end

      def login_params
        params.permit(:email, :password)
      end
    end
  end
end
