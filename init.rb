# frozen_string_literal: true

require 'redmine'

plugin_lib = File.expand_path('lib', __dir__)
$LOAD_PATH.unshift(plugin_lib) unless $LOAD_PATH.include?(plugin_lib)

require 'redmine_mentions_inbox/patches/mentionable_patch'

apply_redmine_mentions_inbox_patches = proc do
  [Issue, Journal].each do |klass|
    next if klass < RedmineMentionsInbox::Patches::MentionablePatch

    klass.include RedmineMentionsInbox::Patches::MentionablePatch
  end
end

apply_redmine_mentions_inbox_patches.call
Rails.configuration.to_prepare(&apply_redmine_mentions_inbox_patches)

Redmine::Plugin.register :redmine_mentions_inbox do
  name 'Redmine Mentions Inbox'
  author 'Redmine Services'
  description 'Adds an in-app inbox for user mentions in issues and comments'
  version '1.0.0'
  url 'https://github.com/redmineservices/redmine_mentions_inbox'
  author_url 'https://github.com/redmineservices'
  requires_redmine version_or_higher: '5.0.0'

  settings default: {'retention_days' => '180'}, partial: 'settings/mentions_inbox'

  menu :account_menu,
       :mentions_inbox,
       {controller: '/mention_notifications', action: 'index'},
       caption: proc {
         label = I18n.t(:label_mentions_inbox)
         count = begin
           if User.current.logged? && MentionNotification.table_exists?
             MentionNotification.where(user_id: User.current.id, read_at: nil).
               visible_to(User.current).count
           else
             0
           end
         rescue ActiveRecord::StatementInvalid
           0
         end
         count.positive? ? "#{label} (#{count})" : label
       },
       icon: 'email',
       if: proc {User.current.logged?},
       before: :my_account
end
