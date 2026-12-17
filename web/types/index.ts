// BadoRanker API契約に対応する型定義 (docs/DESIGN.md 準拠)

export type PlayerType = 'attack' | 'defense' | 'allround'

export type BackgroundTheme = 'default' | 'forest' | 'gold' | 'night'

/** 0: 右利き, 1: 左利き */
export type Handedness = 0 | 1

/** 0: 男性, 1: 女性 */
export type Gender = 0 | 1

export type UserRole = 'player' | 'admin'

export type MatchType = 'singles' | 'doubles'

export type SubmissionStatus = 'pending' | 'approved' | 'rejected'

export interface User {
  id: number
  email: string
  role: UserRole
}

export interface Badge {
  id: number
  name: string
  icon: string
  description: string
}

export interface FeaturedBadge extends Badge {
  featured_position: number
}

export interface PlayerBadge extends Badge {
  acquired: boolean
  featured_position: number | null
}

export interface Player {
  id: number
  user_id?: number
  name: string
  player_type: PlayerType
  rank_position: number
  photo_url: string | null
  club: string | null
  handedness: Handedness
  gender: Gender
  favorite_shot: string | null
  /** スマッシュの速さ (1〜10の10段階評価) */
  smash_speed: number
  bio: string | null
  background_theme: BackgroundTheme
  stat_attack: number
  stat_defense: number
  stat_technique: number
  stat_speed: number
  stat_stamina: number
  stat_mental: number
}

export interface PlayerListItem {
  id: number
  name: string
  rank_position: number
  player_type: PlayerType
  photo_url: string | null
  stat_attack: number
  stat_defense: number
  stat_speed: number
  stat_mental: number
  featured_badges: FeaturedBadge[]
}

export interface PairMember {
  id: number
  name: string
}

export interface PairListItem {
  id: number
  rank_position: number
  compatibility_score: number
  wins: number
  losses: number
  win_rate: number
  members: PairMember[]
}

export interface PairCompatibility {
  pair_id: number
  partner: PairMember
  compatibility_score: number
  win_rate: number
}

export interface MatchRecord {
  id: number
  match_type: MatchType
  challenger_id: number
  defender_id: number
  challenger_won: boolean
  challenger_rank_before: number
  defender_rank_before: number
  played_at: string
}

export interface PlayerDetail extends Player {
  badges: PlayerBadge[]
  pair_compatibilities: PairCompatibility[]
  recent_matches: MatchRecord[]
}

export interface Quest {
  id: number
  title: string
  description: string
  badge: Badge
  my_submission_status: SubmissionStatus | null
}

export interface QuestSubmission {
  id: number
  quest_id: number
  player_id: number
  reviewer_id: number | null
  evidence_url: string | null
  status: SubmissionStatus
  quest?: Quest
  player?: { id: number; name: string }
}

export type ChallengeStatus = 'invited' | 'accepted' | 'rejected' | 'result_reported' | 'result_denied' | 'completed'

export interface ChallengeItem {
  id: number
  match_type: MatchType
  status: ChallengeStatus
  challenger_id: number
  defender_id: number
  challenger_name: string | null
  defender_name: string | null
  challenger_won: boolean | null
  updated_at: string
}

export interface AuthResponse {
  token: string
  user: User
  player: Player
}

export interface ApiErrorResponse {
  errors: string[]
}
