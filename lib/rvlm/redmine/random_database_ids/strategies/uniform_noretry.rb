require_relative "../logger"
require_relative "../strategy"

module Rvlm::Redmine::RandomDatabaseIds

  module Strategies

    class UniformNoretry < Strategy

      STRATEGY_NAME = "uniform_noretry".freeze
      register STRATEGY_NAME

      def initialize(params)
        @min = params.fetch("min").to_i
        @max = params.fetch("max").to_i
        assert @min < @max, "min must be less than max"
      end

      def sql_statements(table_name)
        qq_table = qq_ident(table_name)
        qq_func = qq_rvlm_func_name(table_name)

        sql_create_function = <<~SQL
          CREATE OR REPLACE FUNCTION #{qq_func}()
            RETURNS integer
            LANGUAGE plpgsql
          AS $fn$
          BEGIN
            RETURN random(#{@min}::integer, #{@max}::integer);
          END;
          $fn$
        SQL

        sql_alter_default = <<~SQL
          ALTER TABLE #{qq_table} ALTER COLUMN id SET DEFAULT #{qq_func}()
        SQL

        [sql_create_function, sql_alter_default]
      end
    end
  end
end
