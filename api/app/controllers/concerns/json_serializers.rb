# レスポンスJSONを組み立てる共通ヘルパー群。
# シリアライザgemを使わず、DESIGN.mdのAPI契約どおりのHashを手組みする。
module JsonSerializers
  extend ActiveSupport::Concern

  private

  def user_json(user)
    {
      id: user.id,
      email: user.email,
      role: user.role
    }
  end

  def badge_json(badge)
    {
      id: badge.id,
      name: badge.name,
      icon: badge.icon,
      description: badge.description
    }
  end

  def featured_badges_json(player)
    player.player_badges.where.not(featured_position: nil).order(:featured_position)
          .includes(:badge).map do |player_badge|
      badge_json(player_badge.badge).merge(featured_position: player_badge.featured_position)
    end
  end

  # 全バッジ一覧 (取得済みは acquired: true、未取得はシルエット表示用に false)
  def player_badges_json(player)
    owned = player.player_badges.index_by(&:badge_id)
    Badge.order(:id).map do |badge|
      player_badge = owned[badge.id]
      badge_json(badge).merge(
        acquired: player_badge.present?,
        featured_position: player_badge&.featured_position
      )
    end
  end

  def player_summary_json(player)
    {
      id: player.id,
      name: player.name,
      player_type: player.player_type,
      rank_position: player.rank_position,
      photo_url: player.photo_url,
      club: player.club,
      stat_attack: player.stat_attack,
      stat_defense: player.stat_defense,
      stat_speed: player.stat_speed,
      stat_mental: player.stat_mental,
      featured_badges: featured_badges_json(player)
    }
  end

  def pair_summary_json(pair)
    {
      id: pair.id,
      name: pair.name,
      rank_position: pair.rank_position,
      compatibility_score: pair.compatibility_score,
      wins: pair.wins,
      losses: pair.losses,
      win_rate: pair.win_rate,
      members: pair.players.order(:id).map { |player| { id: player.id, name: player.name } }
    }
  end

  def match_json(match)
    {
      id: match.id,
      match_type: match.match_type,
      challenger_id: match.challenger_id,
      defender_id: match.defender_id,
      challenger_name: match.challenger&.name,
      defender_name: match.defender&.name,
      challenger_won: match.challenger_won,
      challenger_rank_before: match.challenger_rank_before,
      defender_rank_before: match.defender_rank_before,
      played_at: match.played_at
    }
  end

  def challenge_json(challenge)
    {
      id: challenge.id,
      match_type: challenge.match_type,
      status: challenge.status,
      challenger_id: challenge.challenger_id,
      defender_id: challenge.defender_id,
      challenger_name: challenge.challenger&.name,
      defender_name: challenge.defender&.name,
      challenger_won: challenge.challenger_won,
      updated_at: challenge.updated_at
    }
  end

  def player_detail_json(player)
    player_summary_json(player).merge(
      user_id: player.user_id,
      handedness: Player.handednesses[player.handedness], # フロント契約は 0:right 1:left の数値
      gender: Player.genders[player.gender], # フロント契約は 0:male 1:female の数値
      favorite_shot: player.favorite_shot,
      smash_speed: player.smash_speed,
      bio: player.bio,
      background_theme: player.background_theme,
      stat_attack: player.stat_attack,
      stat_defense: player.stat_defense,
      stat_technique: player.stat_technique,
      stat_speed: player.stat_speed,
      stat_stamina: player.stat_stamina,
      stat_mental: player.stat_mental,
      win_rate: player.win_rate,
      badges: player_badges_json(player),
      pair_compatibilities: pair_compatibilities_json(player),
      recent_matches: player.recent_matches.map { |match| match_json(match) }
    )
  end

  # ペア相性TOP3 (パートナー視点の形に変換)
  def pair_compatibilities_json(player)
    player.top_pairs.map do |pair|
      partner = pair.players.where.not(id: player.id).first
      {
        pair_id: pair.id,
        partner: partner && { id: partner.id, name: partner.name },
        compatibility_score: pair.compatibility_score,
        win_rate: pair.win_rate
      }
    end
  end

  def quest_submission_json(submission)
    {
      id: submission.id,
      quest_id: submission.quest_id,
      player_id: submission.player_id,
      reviewer_id: submission.reviewer_id,
      evidence_url: submission.evidence_url,
      status: submission.status,
      quest: {
        id: submission.quest.id,
        title: submission.quest.title,
        description: submission.quest.description,
        badge: badge_json(submission.quest.badge)
      },
      player: submission.player && { id: submission.player.id, name: submission.player.name },
      created_at: submission.created_at,
      updated_at: submission.updated_at
    }
  end

  def quest_json(quest, player: nil)
    submission = player && quest.quest_submissions.where(player_id: player.id).order(created_at: :desc).first

    {
      id: quest.id,
      title: quest.title,
      description: quest.description,
      badge: badge_json(quest.badge),
      my_submission_status: submission&.status
    }
  end
end
