Rails.application.routes.draw do
  namespace :api do
    namespace :v1 do
      # 認証
      post "auth/register", to: "auth#register"
      post "auth/login", to: "auth#login"
      get "auth/me", to: "auth#me"

      # ランキング
      get "rankings/singles", to: "rankings#singles"
      get "rankings/doubles", to: "rankings#doubles"

      # プレイヤー
      resources :players, only: [:show, :update]

      # チャレンジ・試合
      resources :challenges, only: [:create] do
        collection do
          get :mine
        end
        member do
          patch :accept
          patch :reject
          patch :report_result
          patch :confirm_result
          patch :deny_result
          patch :acknowledge
          patch :cancel
        end
      end
      resources :matches, only: [:index]

      # クエスト・提出
      resources :quests, only: [:index] do
        resources :submissions, only: [:create], controller: "quest_submissions"
      end
      get "quest_submissions/reviewable", to: "quest_submissions#reviewable"
      patch "quest_submissions/:id/approve", to: "quest_submissions#approve"
      patch "quest_submissions/:id/reject", to: "quest_submissions#reject"

      # バッジ
      resources :badges, only: [:index]

      # 管理者
      namespace :admin do
        resources :players, only: [:index, :show, :create, :update, :destroy]
        resources :pairs, only: [:index, :show, :create, :update, :destroy]
        resources :quests, only: [:index, :show, :create, :update, :destroy]
        resources :badges, only: [:index, :show, :create, :update, :destroy]
        resources :matches, only: [:index, :show, :create, :update, :destroy]
        patch "rankings", to: "rankings#update"
      end
    end
  end
end
