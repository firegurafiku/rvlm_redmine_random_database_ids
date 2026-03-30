require_relative "random_database_ids/configuration"
require_relative "random_database_ids/logger"
require_relative "random_database_ids/strategy"
require_relative "random_database_ids/strategies/coprime_scatter"
require_relative "random_database_ids/strategies/uniform_noretry"

module Rvlm::Redmine::RandomDatabaseIds

  PLUGIN_ROOT = File.expand_path("../../..", __dir__)

  def self.apply!
    config_path = File.join(PLUGIN_ROOT, "config", "configuration.yml")
    unless File.exist?(config_path)
      Logger.abort "Configuration file not found: #{config_path}"
    end

    unless ActiveRecord::Base.connection.adapter_name =~ /PostgreSQL/i
      Logger.abort "This plugin requires PostgreSQL. " \
                   "Current adapter: #{ActiveRecord::Base.connection.adapter_name}"
    end

    configuration = Configuration.load(config_path)
    if configuration.entries.empty?
      Logger.abort "Configuration contains no table entries: #{config_path}"
    end

    apply_entries!(configuration.entries)
  end

  def self.apply_entries!(entries)
    connection = ActiveRecord::Base.connection

    entries.each do |entry|
      table = entry[:table]
      strategy = entry[:strategy]

      unless connection.table_exists?(table)
        Logger.abort "Table does not exist: #{table}"
      end

      strategy.sql_statements(table).each do |sql|
        Logger.info "Executing: #{sql.lines.first.strip}..."
        connection.execute(sql)
      end

      strategy_name = Strategy.get_strategy_name(strategy)
      Logger.info "Applied #{strategy_name} strategy to '#{table}.id'."
    end
  end
end
