Rails.application.config.middleware.insert_before 0, Rack::Cors do
  allow do
    # 複数オリジンをカンマ区切りで指定可能。未指定時はNuxtのデフォルト開発ポート。
    origins ENV.fetch("FRONTEND_ORIGIN", "http://localhost:3001").split(",").map(&:strip)

    resource "*",
      headers: :any,
      methods: [:get, :post, :put, :patch, :delete, :options, :head],
      expose: ["Authorization"]
  end
end
