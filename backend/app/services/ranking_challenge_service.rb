# 差し込み方式のランキングチャレンジを Player / Pair 共通で処理するサービス。
#
# - チャレンジ可能条件: challenger.rank_position > defender.rank_position (下位→上位のみ)
# - 勝利時: challenger が defender の順位に差し込まれ、
#           defender以下 challenger の旧順位未満のエンティティは全員1つ降格する
# - 敗北時: 順位変動なし
# - 試合は必ず matches に記録する (変動前の順位も保存)
class RankingChallengeService
  Result = Struct.new(:success?, :match, :errors, keyword_init: true)

  class ChallengeError < StandardError; end

  def self.call(**kwargs)
    new(**kwargs).call
  end

  def initialize(match_type:, challenger:, defender:, challenger_won:, played_at: nil)
    @match_type = match_type.to_s
    @challenger = challenger
    @defender = defender
    @challenger_won = ActiveModel::Type::Boolean.new.cast(challenger_won)
    @played_at = played_at || Time.current
  end

  def call
    validate!

    match = nil

    ActiveRecord::Base.transaction do
      match = Match.create!(
        match_type: @match_type,
        challenger_id: @challenger.id,
        defender_id: @defender.id,
        challenger_won: @challenger_won,
        challenger_rank_before: @challenger.rank_position,
        defender_rank_before: @defender.rank_position,
        played_at: @played_at
      )

      record_win_loss! if doubles?
      insert_challenger! if @challenger_won
    end

    Result.new(success?: true, match: match, errors: [])
  rescue ChallengeError => e
    Result.new(success?: false, match: nil, errors: [e.message])
  rescue ActiveRecord::RecordInvalid => e
    Result.new(success?: false, match: nil, errors: e.record.errors.full_messages)
  end

  private

  def doubles?
    @match_type == "doubles"
  end

  def klass
    doubles? ? Pair : Player
  end

  def validate!
    unless %w[singles doubles].include?(@match_type)
      raise ChallengeError, "match_typeが不正です"
    end

    unless @challenger.is_a?(klass) && @defender.is_a?(klass)
      raise ChallengeError, "match_typeとchallenger_id/defender_idの種別が一致しません"
    end

    if @challenger.id == @defender.id
      raise ChallengeError, "自分自身にはチャレンジできません"
    end

    if @challenger.rank_position <= @defender.rank_position
      raise ChallengeError, "下位ランクから上位ランクへのみチャレンジできます"
    end
  end

  # ダブルスのみ pairs.wins / pairs.losses を更新する
  def record_win_loss!
    if @challenger_won
      @challenger.increment!(:wins)
      @defender.increment!(:losses)
    else
      @challenger.increment!(:losses)
      @defender.increment!(:wins)
    end
  end

  # 差し込み方式の順位更新。rank_position の unique制約に衝突しないよう、
  # challengerを一時的な負の値へ退避してから、対象範囲を降順に1つずつ繰り下げる。
  def insert_challenger!
    old_position = @challenger.rank_position
    new_position = @defender.rank_position

    sentinel = -(old_position) - 1 # 既存の正の順位とは絶対に衝突しない一時値
    @challenger.update_column(:rank_position, sentinel)

    (new_position...old_position).to_a.reverse_each do |position|
      entity = klass.find_by(rank_position: position)
      next unless entity

      entity.update_column(:rank_position, position + 1)
    end

    @challenger.update_column(:rank_position, new_position)
  end
end
