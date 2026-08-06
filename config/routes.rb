# frozen_string_literal: true

get 'my/mentions', to: 'mention_notifications#index', as: :mention_notifications
post 'my/mentions/read_all', to: 'mention_notifications#read_all', as: :read_all_mention_notifications
get 'my/mentions/:id', to: 'mention_notifications#show', as: :mention_notification
patch 'my/mentions/:id', to: 'mention_notifications#update'
