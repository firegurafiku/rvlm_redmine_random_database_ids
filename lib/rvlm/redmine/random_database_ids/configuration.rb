require "yaml"
require_relative "logger"
require_relative "strategy"

# Enabled strategies:
require_relative "strategies/coprime_scatter"
require_relative "strategies/uniform_noretry"
require_relative "strategies/uniformly_stratified_random_coprime_scatter"

module Rvlm::Redmine::RandomDatabaseIds

  class Configuration

    attr_reader :entries

    def self.load(path)
      yaml = YAML.safe_load(File.read(path), aliases: true, permitted_classes: [Symbol])
      new(yaml)
    end

    def initialize(yaml)
      tables = yaml.fetch("tables") do
        Logger.abort "Missing 'tables' key in configuration"
      end

      @entries = tables.map do |table_name, opts|
        strategy_name = opts.fetch("strategy")
        params = opts.reject { |k, _| k == "strategy" }
        strategy = Strategy.build(strategy_name, params)
        { table: table_name, strategy: strategy }
      end
    end
  end
end
