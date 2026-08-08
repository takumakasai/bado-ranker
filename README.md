# 🏸 BadoRanker

バドミントンの個人ランキング・ペアランキングを管理し、チャレンジやクエストを通じて成長し、バッジを獲得できるゲームライクなアプリ。

詳細設計は [docs/DESIGN.md](docs/DESIGN.md) を参照。

## 技術スタック

| 層 | 技術 |
|---|---|
| バックエンド | Ruby on Rails 7 (APIモード) / PostgreSQL / JWT認証 |
| フロントエンド | Nuxt 3 / Vue 3 Composition API / Pinia / axios / TailwindCSS |
| コンテナ | Docker / docker-compose |
| テスト | RSpec (Rails) / Playwright (Nuxt) |
| デプロイ | Render (render.yaml) |

## 起動方法（Docker）

```bash
docker compose up --build
```

- フロントエンド: http://localhost:3001
- API: http://localhost:3000/api/v1

初回起動時にDBマイグレーションが自動実行されます。シードデータ投入:

```bash
docker compose exec backend bin/rails db:seed
```

### シードアカウント

| ロール | メール | パスワード |
|---|---|---|
| 管理者 | admin@example.com | password |
| プレイヤー | seedで生成された各プレイヤー | password |

## テスト

```bash
# Rails (RSpec)
docker compose exec backend bundle exec rspec

# Nuxt (Playwright)
cd frontend && npx playwright test
```

## デプロイ（Render）

リポジトリをGitHubにpushし、RenderのBlueprintで `render.yaml` を指定すると
PostgreSQL / Rails API / Nuxt Web の3サービスが作成されます。
