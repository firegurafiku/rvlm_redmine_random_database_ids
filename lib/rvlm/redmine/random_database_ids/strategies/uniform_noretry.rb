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
        q_table = quote_ident(table_name)
        q_func = quote_ident("rvlm_random_id_#{table_name}")

        create_function = <<~SQL
          CREATE OR REPLACE FUNCTION #{q_func}()
            RETURNS integer
            LANGUAGE plpgsql
          AS $fn$
          BEGIN
            RETURN random(#{@min}::integer, #{@max}::integer);
          END;
          $fn$
        SQL

        alter_default = "ALTER TABLE #{q_table} " \
                        "ALTER COLUMN id SET DEFAULT #{q_func}()"

        [create_function, alter_default]
      end
    end
  end
end
