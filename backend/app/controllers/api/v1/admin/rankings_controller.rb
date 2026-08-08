module Api
  module V1
    module Admin
      class RankingsController < BaseController
        # PATCH /api/v1/admin/rankings  { type: "singles"|"doubles", ordered_ids: [..] }
        def update
          klass = params[:type] == "doubles" ? Pair : Player
          ordered_ids = Array(params[:ordered_ids]).map(&:to_i)

          validate_ordered_ids!(klass, ordered_ids)

          ActiveRecord::Base.transaction do
            # unique制約に衝突しないよう、一旦すべて負の値へ退避してから確定させる
            ordered_ids.each_with_index do |id, index|
              klass.where(id: id).update_all(rank_position: -(index + 1))
            end
            ordered_ids.each_with_index do |id, index|
              klass.where(id: id).update_all(rank_position: index + 1)
            end
          end

          records = klass.order(:rank_position)
          render json: records.map { |record| klass == Pair ? pair_summary_json(record) : player_summary_json(record) }
        end

        private

        def validate_ordered_ids!(klass, ordered_ids)
          if ordered_ids.empty? || ordered_ids.uniq.length != ordered_ids.length
            raise ValidationError, "ordered_idsが不正です"
          end

          existing_ids = klass.pluck(:id)
          if ordered_ids.sort != existing_ids.sort
            raise ValidationError, "ordered_idsには対象の全件を過不足なく含めてください"
          end
        end
      end
    end
  end
end
