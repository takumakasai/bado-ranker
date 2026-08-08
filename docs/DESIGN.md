# BadoRanker 設計ドキュメント

バドミントンの個人・ペアランキング管理 + クエスト/バッジ収集のゲームライクアプリ。

- バックエンド: Rails 7 APIモード (`backend/`) / PostgreSQL / JWT認証
- フロントエンド: Nuxt 3 (`frontend/`) / Pinia / TailwindCSS
- コンテナ: docker-compose (db / backend / frontend)
- デプロイ: Render (render.yaml)

## ディレクトリ構成

```
BadoRanker/
├── backend/          # Rails API
├── frontend/         # Nuxt 3
├── docs/             # 設計ドキュメント
├── docker-compose.yml
└── render.yaml
```

## ER図

```mermaid
erDiagram
    users ||--|| players : has_one
    players ||--o{ player_badges : has_many
    badges ||--o{ player_badges : has_many
    badges ||--o{ quests : has_many
    quests ||--o{ quest_submissions : has_many
    players ||--o{ quest_submissions : submits
    players ||--o{ pair_memberships : has_many
    pairs ||--o{ pair_memberships : has_many
    matches }o--|| players : "challenger/defender (singles)"
    matches }o--|| pairs : "challenger/defender (doubles)"

    users {
        bigint id PK
        string email UK
        string password_digest
        integer role "0:player 1:admin"
    }
    players {
        bigint id PK
        bigint user_id FK
        string name
        integer player_type "enum: attack/defense/control/technique/speed/allround"
        integer rank_position UK "1が最上位"
        string photo_url
        string club
        integer handedness "0:right 1:left"
        string favorite_shot
        text bio
        string background_theme "default/forest/gold/night"
        integer stat_attack "1-100"
        integer stat_defense
        integer stat_technique
        integer stat_speed
        integer stat_stamina
        integer stat_mental
    }
    pairs {
        bigint id PK
        integer rank_position UK
        integer compatibility_score "0-100"
        integer wins
        integer losses
    }
    pair_memberships {
        bigint id PK
        bigint pair_id FK
        bigint player_id FK
    }
    badges {
        bigint id PK
        string name
        string icon "emoji or asset key"
        text description
    }
    player_badges {
        bigint id PK
        bigint player_id FK
        bigint badge_id FK
        integer featured_position "null or 1-3 代表バッジ枠"
    }
    quests {
        bigint id PK
        bigint badge_id FK
        string title
        text description
    }
    quest_submissions {
        bigint id PK
        bigint quest_id FK
        bigint player_id FK
        bigint reviewer_id FK "players.id / 承認者"
        string evidence_url "任意"
        integer status "0:pending 1:approved 2:rejected"
    }
    matches {
        bigint id PK
        integer match_type "0:singles 1:doubles"
        bigint challenger_id "player or pair id"
        bigint defender_id "player or pair id"
        boolean challenger_won
        integer challenger_rank_before
        integer defender_rank_before
        datetime played_at
    }
```

## コアロジック

### ランキングチャレンジ（差し込み方式）
- チャレンジ可能条件: `challenger.rank_position > defender.rank_position`（下位→上位のみ）
- 勝敗のみ（スコアなし）
- **勝利時**: challenger が defender の順位に差し込まれ、defender 以下 challenger の旧順位未満のエンティティは全員 1 つ降格（トランザクション内で実行）
- **敗北時**: 順位変動なし
- 個人 (`players.rank_position`) とペア (`pairs.rank_position`) で共通ロジック → `RankingChallengeService` に切り出す
- 試合は `matches` に必ず記録（変動前の順位も保存）

### クエスト承認
- 提出: 任意の evidence_url 付きで pending 作成。同一クエストに pending 重複提出は不可。既にバッジ保持済みなら提出不可
- 承認者: **そのクエストのバッジを既に保持しているプレイヤーのみ**（adminも可）
- 承認 → `player_badges` 作成（バッジ獲得）

### 代表バッジ
- `player_badges.featured_position` (1-3)。プレイヤー本人が自分の保持バッジから設定

## API 契約（すべて `/api/v1` プレフィックス、JSONのキーはsnake_case）

認証: `Authorization: Bearer <JWT>`。JWT payload: `{ user_id, role, exp }`（HS256、`SECRET_KEY_BASE`で署名、有効期限24h）

### 認証
| Method | Path | 説明 |
|---|---|---|
| POST | /auth/register | `{email, password, name, player_type}` → 201 `{token, user, player}`。rank_positionは最下位+1 |
| POST | /auth/login | `{email, password}` → `{token, user, player}` |
| GET | /auth/me | 現在のユーザー+プレイヤー情報 |

### ランキング・プレイヤー
| Method | Path | 説明 |
|---|---|---|
| GET | /rankings/singles | rank_position昇順のプレイヤー一覧（name, player_type, 代表バッジ含む） |
| GET | /rankings/doubles | ペア一覧（メンバー名、相性スコア、勝率含む） |
| GET | /players/:id | プレイヤー詳細（全プロフィール+能力値+バッジ一覧+代表バッジ+ペア相性TOP3+直近試合履歴） |
| PATCH | /players/:id | 本人 or admin のみ。プロフィール・能力値・代表バッジ(`featured_badge_ids: [..]`最大3)更新 |

### チャレンジ・試合
| Method | Path | 説明 |
|---|---|---|
| POST | /challenges | `{match_type: "singles"\|"doubles", challenger_id, defender_id, challenger_won}` → 順位処理+match作成。バリデーション違反は422 |
| GET | /matches?player_id=&pair_id= | 試合履歴（新しい順） |

### クエスト・バッジ
| Method | Path | 説明 |
|---|---|---|
| GET | /quests | クエスト一覧（バッジ情報、自分の提出状況含む） |
| POST | /quests/:id/submissions | `{evidence_url?}` → pending作成 |
| GET | /quest_submissions/reviewable | 自分が承認者になれるpending一覧 |
| PATCH | /quest_submissions/:id/approve | バッジ保持者のみ。承認+バッジ付与 |
| PATCH | /quest_submissions/:id/reject | バッジ保持者のみ |
| GET | /badges | 全バッジ一覧 |

### Admin（roleがadminのみ、以外は403）
`/admin/players` `/admin/pairs` `/admin/quests` `/admin/badges` `/admin/matches` の標準CRUD（index/show/create/update/destroy）
＋ `PATCH /admin/rankings` — `{type: "singles"|"doubles", ordered_ids: [..]}` で順位を強制一括変更

### エラー形式
`{ "errors": ["メッセージ", ...] }`、401/403/404/422 を使い分け

## フロントエンド画面構成（Nuxt 3）

フッタータブ5つ + 管理者は右上に管理者メニュー:

| Path | 画面 |
|---|---|
| /login, /register | 認証（タブ外） |
| / | ホーム＝個人ランキング |
| /pairs | ペアランキング |
| /quests | クエスト一覧・提出・承認 |
| /profile | 自分のプレイヤー情報（キャラカード） |
| /players/:id | 他プレイヤー情報閲覧 |
| /settings | 設定（ログアウト、テーマ等） |
| /admin/* | Admin Panel（players/pairs/quests/badges/matches/rankings） |

### UI/UX
- 深緑(#14532d系) × 白 × ゴールド(#d4af37系)
- カードUI統一、小さなアニメーション（hover、ランクアップ演出、バッジ獲得モーダル演出）
- プレイヤー情報画面はキャラカード風（写真・タイプ・ランク階級アイコン・代表バッジ3つ・レーダーチャート）
- 未取得バッジはシルエット（grayscale+opacity）、取得済みはカラー
- ランク階級アイコン: 1位=👑 / 2-3位=🥈相当 / 4-10位=金盾 / 11-30位=銀盾 / 31位以下=銅盾（フロント側で rank_position から算出）

## テスト
- Rails: RSpec（model spec / request spec / RankingChallengeService の service spec）
- Nuxt: Playwright（ログイン→ランキング表示→プロフィール表示のE2E。APIはモック可）
