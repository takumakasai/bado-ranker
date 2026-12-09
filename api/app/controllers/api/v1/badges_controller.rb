module Api
  module V1
    class BadgesController < ApplicationController
      # GET /api/v1/badges
      def index
        render json: Badge.order(:id).map { |badge| badge_json(badge) }
      end
    end
  end
end
