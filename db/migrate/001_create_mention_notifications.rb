# frozen_string_literal: true

class CreateMentionNotifications < ActiveRecord::Migration[6.1]
  def change
    create_table :mention_notifications do |t|
      t.references :user, null: false, index: false
      t.references :author, null: false, index: true
      t.references :project, null: false, index: true
      t.references :issue, null: false, index: true
      t.references :journal, null: true, index: true
      t.string :source_type, null: false, limit: 20
      t.bigint :source_id, null: false
      t.bigint :source_version, null: false, default: 0
      t.datetime :read_at
      t.timestamps null: false
    end

    add_index :mention_notifications, [:user_id, :read_at, :created_at],
              name: 'index_mention_notifications_on_user_read_created'
    add_index :mention_notifications, :created_at
    add_index :mention_notifications,
              [:user_id, :source_type, :source_id, :source_version],
              unique: true,
              name: 'index_mention_notifications_on_unique_source'
  end
end
