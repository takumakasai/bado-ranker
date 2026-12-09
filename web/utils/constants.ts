import type { BackgroundTheme, PlayerType } from '~/types'

export interface PlayerTypeOption {
  value: PlayerType
  label: string
  icon: string
}

export const PLAYER_TYPE_OPTIONS: PlayerTypeOption[] = [
  { value: 'attack', label: '攻撃型', icon: '🔥' },
  { value: 'defense', label: '守備型', icon: '🛡️' },
  { value: 'control', label: '展開型', icon: '🧭' },
  { value: 'technique', label: '技巧型', icon: '🎯' },
  { value: 'speed', label: '俊敏型', icon: '💨' },
  { value: 'allround', label: '万能型', icon: '⭐' },
]

export function playerTypeLabel(type: PlayerType): string {
  return PLAYER_TYPE_OPTIONS.find((o) => o.value === type)?.label ?? type
}

export function playerTypeIcon(type: PlayerType): string {
  return PLAYER_TYPE_OPTIONS.find((o) => o.value === type)?.icon ?? '❓'
}

export interface BackgroundThemeOption {
  value: BackgroundTheme
  label: string
  gradient: string
}

export const BACKGROUND_THEME_OPTIONS: BackgroundThemeOption[] = [
  { value: 'default', label: 'デフォルト', gradient: 'from-forest-900 via-forest-800 to-forest-950' },
  { value: 'forest', label: '深緑', gradient: 'from-forest-950 via-forest-800 to-emerald-900' },
  { value: 'gold', label: 'ゴールド', gradient: 'from-gold-600 via-gold-500 to-forest-900' },
  { value: 'night', label: 'ナイト', gradient: 'from-slate-950 via-slate-900 to-forest-950' },
]

export function backgroundThemeGradient(theme: BackgroundTheme | null | undefined): string {
  return BACKGROUND_THEME_OPTIONS.find((o) => o.value === theme)?.gradient ?? BACKGROUND_THEME_OPTIONS[0].gradient
}

/**
 * 能力値 (1-100) を A〜E の5段階に変換する。Aが最上位。
 * A:81-100 / B:61-80 / C:41-60 / D:21-40 / E:1-20
 */
export function statRank(value: number): string {
  if (value > 80) return 'A'
  if (value > 60) return 'B'
  if (value > 40) return 'C'
  if (value > 20) return 'D'
  return 'E'
}

export interface RankTier {
  icon: string
  label: string
  colorClass: string
}

/**
 * ランク階級アイコン算出 (docs/DESIGN.md)
 * 1位=👑 / 2位=🥈 / 3位=🥉 / 4-10位=金盾 / 11-30位=銀盾 / 31位以下=銅盾
 */
export function getRankTier(rankPosition: number): RankTier {
  if (rankPosition === 1) {
    return { icon: '👑', label: '王者', colorClass: 'text-gold-400' }
  }
  if (rankPosition === 2) {
    return { icon: '🥈', label: '2位', colorClass: 'text-slate-200' }
  }
  if (rankPosition === 3) {
    return { icon: '🥉', label: '3位', colorClass: 'text-amber-500' }
  }
  if (rankPosition <= 10) {
    return { icon: '🛡️', label: '金盾', colorClass: 'text-gold-500' }
  }
  if (rankPosition <= 30) {
    return { icon: '🛡️', label: '銀盾', colorClass: 'text-slate-300' }
  }
  return { icon: '🛡️', label: '銅盾', colorClass: 'text-amber-700' }
}
