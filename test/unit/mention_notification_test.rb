# frozen_string_literal: true

require File.expand_path('../test_helper', __dir__)

class MentionNotificationTest < ActiveSupport::TestCase
  fixtures :all

  setup do
    MentionNotification.delete_all
    User.current = User.find(1)
  end

  teardown do
    User.current = nil
  end

  test 'creates a notification when a user is mentioned in an issue note' do
    issue = Issue.find(1)
    journal = Journal.create!(journalized: issue, user: User.current, notes: '@jsmith please review this')

    notification = MentionNotification.find_by!(user_id: 2, journal_id: journal.id)
    assert_equal issue, notification.issue
    assert_equal User.current, notification.author
    assert_not notification.read?
  end

  test 'creates a notification for a new mention in an issue description' do
    issue = Issue.find(1)
    issue.description = "#{issue.description}\n\n@dlopper please review this"
    issue.save!

    notification = MentionNotification.find_by!(user_id: 3, source_type: 'Issue', source_id: issue.id)
    assert_equal issue.project, notification.project
    assert_nil notification.journal
  end

  test 'does not notify the author about their own mention' do
    issue = Issue.find(1)
    assert_no_difference 'MentionNotification.count' do
      Journal.create!(journalized: issue, user: User.current, notes: '@admin reminder for myself')
    end
  end

  test 'does not create a notification for a private note the recipient cannot see' do
    role = Role.find(1)
    role.remove_permission! :view_private_notes
    issue = Issue.find(1)

    assert_no_difference 'MentionNotification.count' do
      Journal.create!(journalized: issue, user: User.current,
                      notes: '@jsmith confidential', private_notes: true)
    end
  ensure
    role&.add_permission! :view_private_notes
  end

  test 'marks notifications as read and unread' do
    notification = create_notification

    notification.mark_read!
    assert notification.reload.read?

    notification.mark_unread!
    assert_not notification.reload.read?
  end

  test 'rechecks issue visibility before exposing a notification' do
    notification = create_notification(user: User.find(7), journal: Journal.find(5))

    assert_not notification.visible_to?(notification.user)
    assert notification.visible_to?(User.find(1))
  end

  private

  def create_notification(user: User.find(2), journal: Journal.find(1))
    MentionNotification.create!(
      user: user,
      author: User.find(1),
      project: journal.issue.project,
      issue: journal.issue,
      journal: journal,
      source_type: 'Journal',
      source_id: journal.id,
      source_version: 0
    )
  end
end
