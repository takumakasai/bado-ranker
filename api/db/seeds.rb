# == BadoRanker シードデータ ==
# 再実行してもデータが重複しないよう、既存データを一旦クリアしてから作成する。

ActiveRecord::Base.transaction do
  puts "既存データをクリアしています..."
  Match.delete_all
  QuestSubmission.delete_all
  Quest.delete_all
  PlayerBadge.delete_all
  Badge.delete_all
  PairMembership.delete_all
  Pair.delete_all
  Player.delete_all
  User.delete_all

  puts "管理者を作成しています..."
  admin_user = User.create!(email: "admin@example.com", password: "password", role: :admin)

  puts "プレイヤーを作成しています..."
  player_seeds = [
    { email: "hayate@example.com",   name: "はやて",   player_type: :allround,  club: "青葉バドミントンクラブ", handedness: :right, gender: :male,   favorite_shot: "ジャンプスマッシュ", bio: "コート上の稲妻。誰よりも速く拾い、速く決める。", background_theme: "gold",   stats: [3, 3, 4, 5, 4, 4], smash_speed: 8 },
    { email: "gouwan@example.com",   name: "ごうわん", player_type: :attack,    club: "鉄拳バドミントン部",     handedness: :right, gender: :male,   favorite_shot: "パワースマッシュ",     bio: "一撃必殺のスマッシュでシャトルを叩き潰す。",     background_theme: "night",  stats: [5, 3, 3, 3, 4, 4], smash_speed: 9 },
    { email: "shizuka@example.com",  name: "しずか",   player_type: :allround,  club: "湖畔クラブ",             handedness: :left,  gender: :female, favorite_shot: "ヘアピン",             bio: "静かなコントロールで相手を静かに追い詰める。",     background_theme: "forest", stats: [3, 4, 5, 4, 4, 5], smash_speed: 5 },
    { email: "asuka@example.com",    name: "あすか",   player_type: :allround,  club: "暁バドミントンクラブ",   handedness: :right, gender: :female, favorite_shot: "カットドロップ",       bio: "多彩なショットで相手を翻弄するテクニシャン。",     background_theme: "default",stats: [4, 3, 5, 4, 4, 4], smash_speed: 6 },
    { email: "mamoru@example.com",   name: "まもる",     player_type: :defense,   club: "守護クラブ",             handedness: :right, gender: :male,   favorite_shot: "ロブ",                 bio: "どんな攻撃も拾いきる鉄壁のディフェンス。",         background_theme: "night",  stats: [3, 5, 3, 4, 5, 4], smash_speed: 4 },
    { email: "bannou@example.com",   name: "ばんのう", player_type: :allround,  club: "桜ヶ丘バドミントン部",   handedness: :right, gender: :male,   favorite_shot: "オールラウンド",       bio: "弱点らしい弱点がない、まさに万能選手。",           background_theme: "gold",   stats: [4, 4, 4, 4, 4, 4], smash_speed: 6 },
    { email: "ichigeki@example.com", name: "いちげき",   player_type: :attack,    club: "疾風バドミントン部",     handedness: :left,  gender: :male,   favorite_shot: "クロススマッシュ",     bio: "一撃で試合の流れを変える攻撃的プレイヤー。",       background_theme: "default",stats: [5, 3, 4, 4, 4, 4], smash_speed: 9 },
    { email: "idaten@example.com",   name: "いだてん", player_type: :allround,  club: "青葉バドミントンクラブ", handedness: :right, gender: :male,   favorite_shot: "ドライブ",             bio: "韋駄天の名に恥じぬフットワークの持ち主。",         background_theme: "forest", stats: [3, 3, 4, 5, 5, 3], smash_speed: 7 },
    { email: "teppeki@example.com",  name: "てっぺき",   player_type: :defense,   club: "守護クラブ",             handedness: :right, gender: :male,   favorite_shot: "ブロック",             bio: "氷のように冷静沈着、崩れない鉄壁の守り。",         background_theme: "night",  stats: [3, 5, 3, 3, 5, 5], smash_speed: 4 },
    { email: "hana@example.com",     name: "はな",       player_type: :allround, club: "湖畔クラブ",             handedness: :left,  gender: :female, favorite_shot: "ネットショット",       bio: "華麗な技巧派、コートに咲く一輪の花。",             background_theme: "gold",   stats: [3, 4, 5, 4, 4, 4], smash_speed: 5 }
  ]

  players = player_seeds.each_with_index.map do |seed, index|
    user = User.create!(email: seed[:email], password: "password", role: :player)
    attack, defense, technique, speed, stamina, mental = seed[:stats]

    Player.create!(
      user: user,
      name: seed[:name],
      player_type: seed[:player_type],
      rank_position: index + 1,
      club: seed[:club],
      handedness: seed[:handedness],
      gender: seed[:gender],
      favorite_shot: seed[:favorite_shot],
      bio: seed[:bio],
      background_theme: seed[:background_theme],
      smash_speed: seed[:smash_speed],
      stat_attack: attack,
      stat_defense: defense,
      stat_technique: technique,
      stat_speed: speed,
      stat_stamina: stamina,
      stat_mental: mental
    )
  end

  hayate, gouwan, shizuka, asuka, mamoru, bannou, ichigeki, idaten, teppeki, hana = players

  Player.create!(
    user: admin_user,
    name: "管理者",
    player_type: :allround,
    rank_position: players.size + 1,
    club: "運営事務局",
    handedness: :right,
    gender: :male,
    favorite_shot: "オールラウンド",
    bio: "大会運営を担う管理者アカウント。",
    background_theme: "default",
    smash_speed: 5,
    stat_attack: 3, stat_defense: 3, stat_technique: 3,
    stat_speed: 3, stat_stamina: 3, stat_mental: 3
  )

  puts "ペアを作成しています..."
  pair_seeds = [
    { members: [hayate, idaten],  rank_position: 1, compatibility_score: 92, wins: 12, losses: 3 },
    { members: [gouwan, mamoru],  rank_position: 2, compatibility_score: 78, wins: 9,  losses: 6 },
    { members: [shizuka, hana],   rank_position: 3, compatibility_score: 85, wins: 8,  losses: 4 },
    { members: [asuka, bannou],   rank_position: 4, compatibility_score: 70, wins: 5,  losses: 7 }
  ]

  pairs = pair_seeds.map do |seed|
    pair = Pair.create!(
      rank_position: seed[:rank_position],
      compatibility_score: seed[:compatibility_score],
      wins: seed[:wins],
      losses: seed[:losses]
    )
    seed[:members].each { |player| pair.pair_memberships.create!(player: player) }
    pair
  end

  top_pair, second_pair, third_pair, fourth_pair = pairs

  puts "バッジを作成しています..."
  badge_seeds = [
    { name: "初勝利",             icon: "🏆", description: "初めての勝利を掴んだ証" },
    { name: "連勝街道",           icon: "🔥", description: "3連勝を達成した証" },
    { name: "下剋上",             icon: "⚔️", description: "格上の相手に勝利した証" },
    { name: "皆勤賞",             icon: "📅", description: "月間全練習に参加した証" },
    { name: "スマッシュマスター", icon: "💥", description: "強烈なスマッシュを極めた証" },
    { name: "チームワーク王",     icon: "🤝", description: "ダブルスで息の合ったプレイを見せた証" },
    { name: "早起き修行僧",       icon: "🌅", description: "早朝練習を継続した証" },
    { name: "ムードメーカー",     icon: "🎉", description: "チームの雰囲気を盛り上げた証" }
  ]

  badges = badge_seeds.map { |seed| Badge.create!(seed) }
  badge_first_win, badge_streak, badge_upset, badge_attendance,
    badge_smash, badge_teamwork, badge_early_bird, badge_mood_maker = badges

  puts "クエストを作成しています..."
  quest_seeds = [
    { badge: badge_first_win,   title: "初勝利チャレンジ",           description: "公式戦・練習試合を問わず、誰かに勝利しよう。" },
    { badge: badge_streak,      title: "3連勝チャレンジ",             description: "同じ月の中で3連勝を達成しよう。" },
    { badge: badge_upset,       title: "格上撃破チャレンジ",         description: "自分より上位のプレイヤーにランキングチャレンジで勝利しよう。" },
    { badge: badge_attendance,  title: "皆勤チャレンジ",             description: "1ヶ月間、クラブの練習を全て休まず参加しよう。" },
    { badge: badge_smash,       title: "スマッシュ50本チャレンジ",   description: "1回の練習でスマッシュを50本以上打ち込もう。" },
    { badge: badge_teamwork,    title: "ダブルス神プレイチャレンジ", description: "ダブルスの試合で見事な連携プレイを見せよう。" },
    { badge: badge_early_bird,  title: "早朝練習10回チャレンジ",     description: "朝7時前の早朝練習に10回参加しよう。" },
    { badge: badge_mood_maker,  title: "盛り上げ隊長チャレンジ",     description: "練習や試合の場を盛り上げるムードメーカーになろう。" }
  ]

  quests = quest_seeds.map { |seed| Quest.create!(seed) }

  puts "バッジ付与・代表バッジを設定しています..."
  # 上位プレイヤーには既にいくつかバッジを付与しておく
  PlayerBadge.create!(player: hayate,   badge: badge_first_win,  featured_position: 1)
  PlayerBadge.create!(player: hayate,   badge: badge_streak,     featured_position: 2)
  PlayerBadge.create!(player: hayate,   badge: badge_smash,      featured_position: 3)
  PlayerBadge.create!(player: gouwan,   badge: badge_first_win,  featured_position: 1)
  PlayerBadge.create!(player: gouwan,   badge: badge_upset,      featured_position: 2)
  PlayerBadge.create!(player: shizuka,  badge: badge_first_win,  featured_position: 1)
  PlayerBadge.create!(player: shizuka,  badge: badge_teamwork,   featured_position: 2)
  PlayerBadge.create!(player: asuka,    badge: badge_first_win,  featured_position: 1)
  PlayerBadge.create!(player: mamoru,   badge: badge_first_win)
  PlayerBadge.create!(player: mamoru,   badge: badge_early_bird)
  PlayerBadge.create!(player: idaten,   badge: badge_first_win)
  PlayerBadge.create!(player: idaten,   badge: badge_streak)
  PlayerBadge.create!(player: teppeki,  badge: badge_attendance)
  PlayerBadge.create!(player: hana,     badge: badge_mood_maker, featured_position: 1)

  puts "クエスト提出を作成しています..."
  # 承認済み提出 (バッジ付与に対応するもの)
  QuestSubmission.create!(
    quest: quests[0], player: bannou, reviewer: hayate, status: :approved,
    evidence_url: "https://example.com/evidence/bannou_first_win.jpg"
  )
  PlayerBadge.create!(player: bannou, badge: badge_first_win)
  # レビュー待ち提出
  QuestSubmission.create!(quest: quests[0], player: ichigeki, status: :pending,
                           evidence_url: "https://example.com/evidence/ichigeki_first_win.jpg")
  QuestSubmission.create!(quest: quests[4], player: teppeki, status: :pending)
  # 却下済み提出
  QuestSubmission.create!(quest: quests[6], player: hana, reviewer: mamoru, status: :rejected,
                           evidence_url: "https://example.com/evidence/hana_early_bird.jpg")

  puts "試合履歴を作成しています..."
  now = Time.current

  # シングルス試合履歴
  Match.create!(match_type: :singles, challenger_id: idaten.id, defender_id: hayate.id,
                challenger_won: false, challenger_rank_before: 2, defender_rank_before: 1, played_at: 20.days.ago(now))
  Match.create!(match_type: :singles, challenger_id: bannou.id, defender_id: asuka.id,
                challenger_won: true, challenger_rank_before: 6, defender_rank_before: 4, played_at: 15.days.ago(now))
  Match.create!(match_type: :singles, challenger_id: hana.id, defender_id: mamoru.id,
                challenger_won: false, challenger_rank_before: 10, defender_rank_before: 5, played_at: 10.days.ago(now))
  Match.create!(match_type: :singles, challenger_id: teppeki.id, defender_id: bannou.id,
                challenger_won: true, challenger_rank_before: 9, defender_rank_before: 6, played_at: 5.days.ago(now))
  Match.create!(match_type: :singles, challenger_id: ichigeki.id, defender_id: gouwan.id,
                challenger_won: false, challenger_rank_before: 7, defender_rank_before: 2, played_at: 2.days.ago(now))

  # ダブルス試合履歴
  Match.create!(match_type: :doubles, challenger_id: second_pair.id, defender_id: top_pair.id,
                challenger_won: false, challenger_rank_before: 2, defender_rank_before: 1, played_at: 12.days.ago(now))
  Match.create!(match_type: :doubles, challenger_id: fourth_pair.id, defender_id: third_pair.id,
                challenger_won: true, challenger_rank_before: 4, defender_rank_before: 3, played_at: 6.days.ago(now))
  Match.create!(match_type: :doubles, challenger_id: third_pair.id, defender_id: second_pair.id,
                challenger_won: false, challenger_rank_before: 3, defender_rank_before: 2, played_at: 1.day.ago(now))
end

puts "シード完了: users=#{User.count} players=#{Player.count} pairs=#{Pair.count} " \
     "badges=#{Badge.count} quests=#{Quest.count} quest_submissions=#{QuestSubmission.count} matches=#{Match.count}"
