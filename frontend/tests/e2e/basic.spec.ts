import { expect, test } from '@playwright/test'

const mockToken = 'mock.jwt.token'

const mockUser = { id: 1, email: 'player@example.com', role: 'player' }

const mockPlayer = {
  id: 1,
  name: 'テスト太郎',
  player_type: 'attack',
  rank_position: 2,
  photo_url: null,
  club: 'テストクラブ',
  handedness: 0,
  favorite_shot: 'スマッシュ',
  bio: 'よろしくお願いします',
  background_theme: 'default',
  stat_attack: 80,
  stat_defense: 60,
  stat_technique: 70,
  stat_speed: 75,
  stat_stamina: 65,
  stat_mental: 72,
}

const mockRankings = [
  { id: 1, name: 'テスト太郎', rank_position: 1, player_type: 'attack', featured_badges: [] },
  { id: 2, name: '花子', rank_position: 2, player_type: 'defense', featured_badges: [] },
  { id: 3, name: '次郎', rank_position: 3, player_type: 'speed', featured_badges: [] },
]

const mockPlayerDetail = {
  ...mockPlayer,
  id: 1,
  badges: [],
  pair_compatibilities: [],
  recent_matches: [],
}

test('ログイン → ランキング表示 → プロフィール表示', async ({ page }) => {
  await page.route('**/api/v1/auth/login', async (route) => {
    await route.fulfill({
      status: 200,
      contentType: 'application/json',
      body: JSON.stringify({ token: mockToken, user: mockUser, player: mockPlayer }),
    })
  })

  await page.route('**/api/v1/rankings/singles', async (route) => {
    await route.fulfill({
      status: 200,
      contentType: 'application/json',
      body: JSON.stringify(mockRankings),
    })
  })

  await page.route('**/api/v1/players/1', async (route) => {
    await route.fulfill({
      status: 200,
      contentType: 'application/json',
      body: JSON.stringify(mockPlayerDetail),
    })
  })

  await page.goto('/login')
  await page.getByPlaceholder('you@example.com').fill('player@example.com')
  await page.getByPlaceholder('••••••••').fill('password123')
  await page.getByRole('button', { name: 'ログイン' }).click()

  await expect(page).toHaveURL('/')
  await expect(page.getByText('個人ランキング')).toBeVisible()
  await expect(page.getByText('テスト太郎')).toBeVisible()

  await page.getByText('テスト太郎').first().click()

  await expect(page).toHaveURL('/players/1')
  await expect(page.getByText('プレイヤー情報')).toBeVisible()
})
