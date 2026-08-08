require_relative "boot"

require "rails"
# 必要なフレームワークのみ読み込む (APIモード)
require "active_model/railtie"
require "active_job/railtie"
require "active_record/railtie"
require "action_controller/railtie"

Bundler.require(*Rails.groups)

module BadoRanker
  class Application < Rails::Application
    config.load_defaults 7.1

    # APIオンリーモード
    config.api_only = true

    # config.time_zone = "Tokyo"
    config.active_record.default_timezone = :utc
  end
end
