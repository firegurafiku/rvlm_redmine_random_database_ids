module Rvlm::Redmine::RandomDatabaseIds

  module Strategies

    class CoprimeScatter < Strategy

      STRATEGY_NAME = "coprime_scatter".freeze
      register STRATEGY_NAME

      def initialize(params)
        @multiplier = params.fetch("multiplier").to_i
        assert @multiplier > 0, "multiplier must be positive"

        @modulo = params.fetch("modulo").to_i
        assert @modulo > 0, "modulo must be positive"

        @offset = params.fetch("offset").to_i
        assert @offset >= 0, "offset must be non-negative"
      end

      def sql_statements(table_name)
        q_table = quote_ident(table_name)
        q_func = quote_ident("rvlm_random_id_#{table_name}")
        q_sequence = q_sequence_name(table_name)

        create_function = <<~SQL
          CREATE OR REPLACE FUNCTION #{q_func}()
            RETURNS integer
            LANGUAGE plpgsql
          AS $fn$
          DECLARE
            modulo        CONSTANT  integer := #{@modulo};
            multiplier    CONSTANT  bigint  := #{@multiplier};
            offset_       CONSTANT  integer := #{@offset};
            sequence_val            bigint;
          BEGIN
            sequence_val := nextval(#{q_sequence});
            RETURN ((sequence_val * multiplier) % modulo + offset_) :: integer;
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
