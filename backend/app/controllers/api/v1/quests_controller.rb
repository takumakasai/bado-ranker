module Api
  module V1
    class QuestsController < ApplicationController
      # GET /api/v1/quests
      def index
        quests = Quest.includes(:badge).order(:id)
        render json: quests.map { |quest| quest_json(quest, player: current_player) }
      end
    end
  end
end
