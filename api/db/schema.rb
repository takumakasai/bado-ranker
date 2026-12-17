# This file is auto-generated from the current state of the database. Instead
# of editing this file, please use the migrations feature of Active Record to
# incrementally modify your database, and then regenerate this schema definition.
#
# This file is the source Rails uses to define your schema when running `bin/rails
# db:schema:load`. When creating a new database, `bin/rails db:schema:load` tends to
# be faster and is potentially less error prone than running all of your
# migrations from scratch. Old migrations may fail to apply correctly if those
# migrations use external dependencies or application code.
#
# It's strongly recommended that you check this file into your version control system.

ActiveRecord::Schema[7.1].define(version: 2026_12_18_100000) do
  # These are extensions that must be enabled in order to support this database
  enable_extension "plpgsql"

  create_table "badges", force: :cascade do |t|
    t.string "name", null: false
    t.string "icon", null: false
    t.text "description"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["name"], name: "index_badges_on_name", unique: true
  end

  create_table "challenges", force: :cascade do |t|
    t.integer "match_type", default: 0, null: false
    t.integer "challenger_id", null: false
    t.integer "defender_id", null: false
    t.integer "status", default: 0, null: false
    t.boolean "challenger_won"
    t.boolean "challenger_acknowledged", default: false, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["challenger_id"], name: "index_challenges_on_challenger_id"
    t.index ["defender_id"], name: "index_challenges_on_defender_id"
    t.index ["match_type", "status"], name: "index_challenges_on_match_type_and_status"
  end

  create_table "matches", force: :cascade do |t|
    t.integer "match_type", default: 0, null: false
    t.bigint "challenger_id", null: false
    t.bigint "defender_id", null: false
    t.boolean "challenger_won", null: false
    t.integer "challenger_rank_before", null: false
    t.integer "defender_rank_before", null: false
    t.datetime "played_at", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["match_type", "challenger_id"], name: "index_matches_on_match_type_and_challenger_id"
    t.index ["match_type", "defender_id"], name: "index_matches_on_match_type_and_defender_id"
    t.index ["played_at"], name: "index_matches_on_played_at"
  end

  create_table "pair_memberships", force: :cascade do |t|
    t.bigint "pair_id", null: false
    t.bigint "player_id", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["pair_id", "player_id"], name: "index_pair_memberships_on_pair_id_and_player_id", unique: true
    t.index ["pair_id"], name: "index_pair_memberships_on_pair_id"
    t.index ["player_id"], name: "index_pair_memberships_on_player_id"
  end

  create_table "pairs", force: :cascade do |t|
    t.integer "rank_position", null: false
    t.integer "compatibility_score", default: 50, null: false
    t.integer "wins", default: 0, null: false
    t.integer "losses", default: 0, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["rank_position"], name: "index_pairs_on_rank_position", unique: true
  end

  create_table "player_badges", force: :cascade do |t|
    t.bigint "player_id", null: false
    t.bigint "badge_id", null: false
    t.integer "featured_position"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["badge_id"], name: "index_player_badges_on_badge_id"
    t.index ["player_id", "badge_id"], name: "index_player_badges_on_player_id_and_badge_id", unique: true
    t.index ["player_id"], name: "index_player_badges_on_player_id"
  end

  create_table "players", force: :cascade do |t|
    t.bigint "user_id", null: false
    t.string "name", null: false
    t.integer "player_type", default: 0, null: false
    t.integer "rank_position", null: false
    t.string "photo_url"
    t.string "club"
    t.integer "handedness", default: 0, null: false
    t.string "favorite_shot"
    t.text "bio"
    t.string "background_theme", default: "default", null: false
    t.integer "stat_attack", default: 3, null: false
    t.integer "stat_defense", default: 3, null: false
    t.integer "stat_technique", default: 3, null: false
    t.integer "stat_speed", default: 3, null: false
    t.integer "stat_stamina", default: 3, null: false
    t.integer "stat_mental", default: 3, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.integer "gender", default: 0, null: false
    t.integer "smash_speed", default: 5, null: false
    t.index ["rank_position"], name: "index_players_on_rank_position", unique: true
    t.index ["user_id"], name: "index_players_on_user_id"
  end

  create_table "quest_submissions", force: :cascade do |t|
    t.bigint "quest_id", null: false
    t.bigint "player_id", null: false
    t.bigint "reviewer_id"
    t.string "evidence_url"
    t.integer "status", default: 0, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["player_id"], name: "index_quest_submissions_on_player_id"
    t.index ["quest_id", "player_id", "status"], name: "index_quest_submissions_on_quest_id_and_player_id_and_status"
    t.index ["quest_id"], name: "index_quest_submissions_on_quest_id"
    t.index ["reviewer_id"], name: "index_quest_submissions_on_reviewer_id"
  end

  create_table "quests", force: :cascade do |t|
    t.bigint "badge_id", null: false
    t.string "title", null: false
    t.text "description"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["badge_id"], name: "index_quests_on_badge_id"
  end

  create_table "users", force: :cascade do |t|
    t.string "email", null: false
    t.string "password_digest", null: false
    t.integer "role", default: 0, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["email"], name: "index_users_on_email", unique: true
  end

  add_foreign_key "pair_memberships", "pairs"
  add_foreign_key "pair_memberships", "players"
  add_foreign_key "player_badges", "badges"
  add_foreign_key "player_badges", "players"
  add_foreign_key "players", "users"
  add_foreign_key "quest_submissions", "players"
  add_foreign_key "quest_submissions", "players", column: "reviewer_id"
  add_foreign_key "quest_submissions", "quests"
  add_foreign_key "quests", "badges"
end
