require "yaml"

module Rvlm::Redmine::RandomDatabaseIds

  class Configuration

    attr_reader :entries

    def self.load(path)
      raw = YAML.safe_load(File.read(path), aliases: true, permitted_classes: [Symbol])
      new(raw)
    end

    def initialize(raw)
      @entries = raw.map do |table_name, opts|
        strategy_name = opts.fetch("strategy")
        params = opts.reject { |k, _| k == "strategy" }
        strategy = Strategy.build(strategy_name, params)
        { table: table_name, strategy: strategy }
      end
    end
  end
end
