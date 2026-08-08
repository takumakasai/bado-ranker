module Api
  module V1
    module Admin
      class QuestsController < BaseController
        before_action :set_quest, only: [:show, :update, :destroy]

        def index
          render json: Quest.includes(:badge).order(:id).map { |quest| quest_json(quest) }
        end

        def show
          render json: quest_json(@quest)
        end

        def create
          quest = Quest.new(quest_params)
          quest.save!
          render json: quest_json(quest), status: :created
        end

        def update
          @quest.update!(quest_params)
          render json: quest_json(@quest)
        end

        def destroy
          @quest.destroy!
          head :no_content
        end

        private

        def set_quest
          @quest = Quest.find(params[:id])
        end

        def quest_params
          params.permit(:badge_id, :title, :description)
        end
      end
    end
  end
end
