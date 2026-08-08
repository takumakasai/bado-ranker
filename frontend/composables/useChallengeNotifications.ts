import type { ChallengeItem } from '~/types'

/**
 * ログイン中プレイヤーが関与しているアクティブなチャレンジ一覧をuseStateで共有する。
 * レイアウトの通知バナーとChallengeModal（招待送信直後の即時反映）の両方から利用する。
 */
export function useChallengeNotifications() {
  const asChallenger = useState<ChallengeItem[]>('challenges-as-challenger', () => [])
  const asDefender = useState<ChallengeItem[]>('challenges-as-defender', () => [])

  async function refresh() {
    const authStore = useAuthStore()
    if (!authStore.isLoggedIn || !authStore.player) {
      asChallenger.value = []
      asDefender.value = []
      return
    }

    const api = useApi()
    const { data } = await api.get<{ as_challenger: ChallengeItem[]; as_defender: ChallengeItem[] }>('/challenges/mine')
    asChallenger.value = data.as_challenger
    asDefender.value = data.as_defender
  }

  return { asChallenger, asDefender, refresh }
}
