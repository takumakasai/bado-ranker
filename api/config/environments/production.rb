require "active_support/core_ext/integer/time"

Rails.application.configure do
  config.enable_reloading = false
  config.eager_load = true

  config.consider_all_requests_local = false

  config.action_controller.perform_caching = true
  config.cache_store = :memory_store

  config.active_record.migration_error = :page_load

  config.log_level = ENV.fetch("RAILS_LOG_LEVEL", "info").to_sym

  if ENV["RAILS_LOG_TO_STDOUT"].present?
    logger           = ActiveSupport::Logger.new(STDOUT)
    logger.formatter = config.log_formatter
    config.logger    = ActiveSupport::TaggedLogging.new(logger)
  end

  config.active_support.report_deprecations = false

  config.active_record.dump_schema_after_migration = false

  # secret_key_base はcredentialsを使わず環境変数から取得する
  config.secret_key_base = ENV.fetch("SECRET_KEY_BASE")

  config.require_master_key = false

  config.force_ssl = ENV.fetch("FORCE_SSL", "false") == "true"

  config.log_tags = [:request_id]

  # Render のホストを許可
  config.hosts << "bado-ranker.onrender.com"
end
