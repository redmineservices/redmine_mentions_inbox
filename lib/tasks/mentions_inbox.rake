# frozen_string_literal: true

namespace :redmine do
  namespace :mentions_inbox do
    desc 'Remove expired mention notifications'
    task cleanup: :environment do
      settings = Setting.plugin_redmine_mentions_inbox || {}
      retention_days = settings.fetch('retention_days', '180').to_i.clamp(1, 3650)
      deleted = MentionNotification.where('created_at < ?', retention_days.days.ago).delete_all
      puts "Removed #{deleted} expired mention notification(s)."
    end
  end
end
