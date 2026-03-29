require_relative "lib/rvlm/redmine/random_database_ids"

Redmine::Plugin.register :rvlm_redmine_random_database_ids do
  name "RVLM: PostgreSQL Random Database IDs"
  author "Pavel Kretov"
  description <<~DESC
    Replaces sequential integer IDs with random or quasi-random values
    by altering DEFAULT expressions on 'id' columns in the database. Currently
    supports PostgreSQL only.
  DESC
  version "0.1.0"
  url "https://github.com/firegurafiku/rvlm_redmine_random_database_ids"
end

Rails.configuration.after_initialize do
  Rvlm::Redmine::RandomDatabaseIds.apply!
end
