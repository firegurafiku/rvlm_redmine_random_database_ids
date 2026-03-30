require_relative "../logger"
require_relative "../strategy"

module Rvlm::Redmine::RandomDatabaseIds

  module Strategies

    class UniformlyStratifiedRandomCoprimeScatter < Strategy

      STRATEGY_NAME = "uniformly_stratified_random_coprime_scatter".freeze
      register STRATEGY_NAME

      def initialize(params)
        @stratum_size = params.fetch("stratum_size").to_i
        assert @stratum_size > 0, "stratum_size must be non-negative"

        @multiplier = params.fetch("multiplier").to_i
        assert @multiplier > 0, "multiplier must be positive"

        @modulo = params.fetch("modulo").to_i
        assert @modulo > 0, "modulo must be positive"

        @offset = params.fetch("offset").to_i
        assert @offset >= 0, "offset must be non-negative"
      end

      def sql_statements(table_name)
        qq_table = qq_ident(table_name)
        qq_func = qq_rvlm_func_name(table_name)
        q_sequence = q_redmine_seq_name(table_name)

        sql_create_function = <<~SQL
          CREATE OR REPLACE FUNCTION #{qq_func}()
            RETURNS integer
            LANGUAGE plpgsql
          AS $fn$
          DECLARE
            stratum_size  CONSTANT  bigint  := #{@stratum_size};
            modulo        CONSTANT  bigint  := #{@modulo};
            multiplier    CONSTANT  bigint  := #{@multiplier};
            offset_       CONSTANT  bigint  := #{@offset};
            sequence_val            bigint;
            random_offset           bigint;
          BEGIN
            sequence_val := nextval(#{q_sequence});
            random_offset := random(0, stratum_size - 1);

            RETURN (
              ((stratum_size * sequence_val + random_offset)
                                    * multiplier) % modulo + offset_
            ) :: integer;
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
