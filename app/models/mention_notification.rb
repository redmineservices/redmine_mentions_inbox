# frozen_string_literal: true

class MentionNotification < ActiveRecord::Base
  belongs_to :user
  belongs_to :author, class_name: 'User'
  belongs_to :project
  belongs_to :issue
  belongs_to :journal, optional: true

  validates :source_type, inclusion: {in: %w[Issue Journal]}
  validates :source_id, :source_version, presence: true
  validates :user_id, uniqueness: {scope: %i[source_type source_id source_version]}

  scope :recent_first, -> {order(created_at: :desc, id: :desc)}
  scope :unread, -> {where(read_at: nil)}

  def self.visible_to(viewer)
    return none unless viewer&.logged?

    issue_condition = Issue.visible_condition(viewer)
    journal_condition = Journal.visible_notes_condition(viewer, skip_pre_condition: true)
    joins(issue: :project).
      left_joins(:journal).
      where(issue_condition).
      where("#{table_name}.journal_id IS NULL OR (#{journal_condition})")
  end

  def read?
    read_at.present?
  end

  def mark_read!
    update_column(:read_at, Time.current) unless read?
  end

  def mark_unread!
    update_column(:read_at, nil) if read?
  end

  def visible_to?(viewer)
    self.class.where(id: id).visible_to(viewer).exists?
  rescue ActiveRecord::RecordNotFound
    false
  end

  def source_text
    journal ? journal.notes.to_s : issue.description.to_s
  end

  def source_label
    journal ? :label_mentions_inbox_comment : :label_mentions_inbox_description
  end

  def anchor
    journal_id ? "change-#{journal_id}" : nil
  end
end
