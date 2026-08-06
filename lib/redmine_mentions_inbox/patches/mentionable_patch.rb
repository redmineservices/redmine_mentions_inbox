# frozen_string_literal: true

module RedmineMentionsInbox
  module Patches
    module MentionablePatch
      def self.included(base)
        base.after_commit :redmine_mentions_inbox_create_notifications
      end

      private

      def redmine_mentions_inbox_create_notifications
        recipients = Array(mentioned_users)
        return if recipients.empty?

        issue = is_a?(Journal) ? journalized : self
        return unless issue.is_a?(Issue) && issue.persisted?

        actor = if is_a?(Journal)
                  user
                elsif User.current.logged?
                  User.current
                else
                  author
                end
        return unless actor&.persisted?

        recipients.each do |recipient|
          next if recipient.id == actor.id
          next unless redmine_mentions_inbox_visible_to?(issue, recipient)

          attributes = {
            user_id: recipient.id,
            author_id: actor.id,
            project_id: issue.project_id,
            issue_id: issue.id,
            journal_id: (id if is_a?(Journal)),
            source_type: self.class.base_class.name,
            source_id: id,
            source_version: redmine_mentions_inbox_source_version
          }
          MentionNotification.find_or_create_by!(
            attributes.slice(:user_id, :source_type, :source_id, :source_version)
          ) {|notification| notification.assign_attributes(attributes)}
        rescue ActiveRecord::RecordNotUnique
          next
        rescue StandardError => error
          Rails.logger.error(
            "[redmine_mentions_inbox] Could not create notification: #{error.class}: #{error.message}"
          )
        end
      end

      def redmine_mentions_inbox_visible_to?(issue, recipient)
        return false unless issue.visible?(recipient)
        return true unless is_a?(Journal) && private_notes?

        user_id == recipient.id || recipient.allowed_to?(:view_private_notes, issue.project)
      end

      def redmine_mentions_inbox_source_version
        if is_a?(Journal)
          timestamp = respond_to?(:updated_on) ? updated_on : created_on
          timestamp.to_i
        else
          lock_version.to_i
        end
      end
    end
  end
end
