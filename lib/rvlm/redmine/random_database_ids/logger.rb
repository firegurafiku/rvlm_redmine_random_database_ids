module Rvlm::Redmine::RandomDatabaseIds

  class Logger

    TAG = "[rvlm_redmine_random_database_ids]".freeze

    def self.info(msg)  = Rails.logger.info  "#{TAG} #{msg}"
    def self.warn(msg)  = Rails.logger.warn  "#{TAG} #{msg}"
    def self.error(msg) = Rails.logger.error "#{TAG} #{msg}"
    def self.fatal(msg) = Rails.logger.fatal "#{TAG} #{msg}"

    def self.abort(msg)
      fatal(msg)
      raise "#{TAG} #{msg}"
    end

    def self.assert(condition, msg)
      abort(msg) unless condition
    end
  end
end
