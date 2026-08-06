# frozen_string_literal: true

module MentionNotificationsHelper
  def mention_notification_excerpt(notification, length: 180)
    truncate(notification.source_text.squish, length: length)
  end

  def mention_notification_css_classes(notification)
    classes = ['mention-notification']
    classes << 'mention-notification--unread' unless notification.read?
    classes.join(' ')
  end
end
