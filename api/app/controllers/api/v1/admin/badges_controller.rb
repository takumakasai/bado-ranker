module Api
  module V1
    module Admin
      class BadgesController < BaseController
        before_action :set_badge, only: [:show, :update, :destroy]

        def index
          render json: Badge.order(:id).map { |badge| badge_json(badge) }
        end

        def show
          render json: badge_json(@badge)
        end

        def create
          badge = Badge.new(badge_params)
          badge.save!
          render json: badge_json(badge), status: :created
        end

        def update
          @badge.update!(badge_params)
          render json: badge_json(@badge)
        end

        def destroy
          @badge.destroy!
          head :no_content
        end

        private

        def set_badge
          @badge = Badge.find(params[:id])
        end

        def badge_params
          params.permit(:name, :icon, :description)
        end
      end
    end
  end
end
