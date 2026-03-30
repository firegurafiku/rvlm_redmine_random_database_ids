require_relative "logger"

module Rvlm::Redmine::RandomDatabaseIds

  class Strategy
    REGISTRY = {}

    def self.register(name)
      name = name.to_s
      if REGISTRY.key?(name) && REGISTRY[name] != self
        Logger.abort "Strategy already registered: #{name}"
      end

      REGISTRY[name] = self
    end

    def self.get_strategy_name(strategy)
      REGISTRY.each do |name, klass|
        return name if strategy.is_a?(klass)
      end

      Logger.abort "Unknown strategy class: #{strategy.class.name}"
    end

    def self.build(name, params)
      klass = REGISTRY[name.to_s]
      Logger.abort "Unknown strategy: #{name}" unless klass
      klass.new(params)
    end

    # Returns an array of SQL statements to execute for the given table.
    def sql_statements(table_name)
      raise NotImplementedError
    end

    protected

    def assert(condition, msg)
      Logger.assert(condition, "#{self.class::STRATEGY_NAME}: #{msg}")
    end

    def qq_ident(name)
      unless name.to_s =~ /\A[a-zA-Z_][a-zA-Z0-9_]*\z/
        Logger.abort "Invalid identifier: #{name.inspect}"
      end
      %("#{name}")
    end

    def qq_rvlm_func_name(table_name)
      qq_ident("rvlm_random_id_#{table_name}")
    end

    def q_redmine_seq_name(table_name)
      "'#{table_name}_id_seq'::regclass"
    end
  end
end
