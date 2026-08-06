# frozen_string_literal: true

class MentionNotificationsController < ApplicationController
  before_action :require_login
  before_action :find_notification, only: %i[show update]

  helper :issues

  def index
    scope = MentionNotification.where(user_id: User.current.id).visible_to(User.current).recent_first
    scope = scope.unread if params[:status] == 'unread'
    scope = scope.where(project_id: params[:project_id]) if params[:project_id].present?

    @notification_count = scope.count
    @notification_pages = Paginator.new(@notification_count, per_page_option, params['page'])
    @notifications = scope.
      includes(:author, :project, :issue, :journal).
      limit(@notification_pages.per_page).
      offset(@notification_pages.offset)
    @unread_count = MentionNotification.where(user_id: User.current.id).visible_to(User.current).unread.count
    @projects = Project.where(
      id: MentionNotification.where(user_id: User.current.id).visible_to(User.current).select(:project_id)
    ).visible.order(:name)
  end

  def show
    unless @notification.visible_to?(User.current)
      @notification.destroy
      render_404
      return
    end

    @notification.mark_read!
    redirect_to issue_path(@notification.issue, anchor: @notification.anchor)
  end

  def update
    unless @notification.visible_to?(User.current)
      render_404
      return
    end

    if ActiveModel::Type::Boolean.new.cast(params[:unread])
      @notification.mark_unread!
    else
      @notification.mark_read!
    end
    redirect_back fallback_location: mention_notifications_path
  end

  def read_all
    MentionNotification.where(user_id: User.current.id, read_at: nil).update_all(read_at: Time.current)
    flash[:notice] = l(:notice_mentions_inbox_all_read)
    redirect_to mention_notifications_path
  end

  private

  def find_notification
    @notification = MentionNotification.where(user_id: User.current.id).find(params[:id])
  end
end
