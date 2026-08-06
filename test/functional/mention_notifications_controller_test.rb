# frozen_string_literal: true

require File.expand_path('../test_helper', __dir__)

class MentionNotificationsControllerTest < ActionController::TestCase
  fixtures :all

  setup do
    MentionNotification.delete_all
    @user = User.find(2)
    @issue = Issue.find(1)
    @journal = Journal.find(1)
    @notification = create_notification(user: @user)
  end

  test 'requires authentication' do
    get :index

    assert_response :redirect
    assert_redirected_to signin_path(back_url: mention_notifications_url)
  end

  test 'lists only notifications owned by the current user' do
    other = create_notification(user: User.find(3), journal: Journal.find(2))
    @request.session[:user_id] = @user.id

    get :index

    assert_response :success
    assert_select "#mention-notification-#{@notification.id}", count: 1
    assert_select "#mention-notification-#{other.id}", count: 0
    assert_select 'a', text: /mentioned you in issue #1/
    assert_select '#account a.mentions-inbox', text: /Mentions \(1\)/
  end

  test 'filters unread notifications' do
    @notification.mark_read!
    unread = create_notification(user: @user, journal: Journal.find(2))
    @request.session[:user_id] = @user.id

    get :index, params: {status: 'unread'}

    assert_response :success
    assert_select "#mention-notification-#{@notification.id}", count: 0
    assert_select "#mention-notification-#{unread.id}", count: 1
  end

  test 'opens the issue and marks the notification as read' do
    @request.session[:user_id] = @user.id

    get :show, params: {id: @notification.id}

    assert_redirected_to issue_path(@issue, anchor: "change-#{@journal.id}")
    assert @notification.reload.read?
  end

  test 'does not expose a private note after permissions are removed' do
    role = Role.find(1)
    role.remove_permission! :view_private_notes
    private_journal = Journal.create!(journalized: @issue, user: User.find(1),
                                      notes: 'Private note', private_notes: true)
    notification = create_notification(user: @user, journal: private_journal)
    @request.session[:user_id] = @user.id

    get :show, params: {id: notification.id}

    assert_response :not_found
    assert_not MentionNotification.exists?(notification.id)
  ensure
    role&.add_permission! :view_private_notes
  end

  test 'marks one notification as read and unread' do
    @request.session[:user_id] = @user.id

    patch :update, params: {id: @notification.id}
    assert @notification.reload.read?

    patch :update, params: {id: @notification.id, unread: true}
    assert_not @notification.reload.read?
  end

  test 'marks all current user notifications as read' do
    own_second = create_notification(user: @user, journal: Journal.find(2))
    other = create_notification(user: User.find(3), journal: Journal.find(3))
    @request.session[:user_id] = @user.id

    post :read_all

    assert_redirected_to mention_notifications_path
    assert @notification.reload.read?
    assert own_second.reload.read?
    assert_not other.reload.read?
  end

  test 'cannot access another users notification' do
    other = create_notification(user: User.find(3), journal: Journal.find(2))
    @request.session[:user_id] = @user.id

    assert_raises ActiveRecord::RecordNotFound do
      get :show, params: {id: other.id}
    end
  end

  private

  def create_notification(user:, journal: @journal)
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
