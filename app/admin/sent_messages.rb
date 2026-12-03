ActiveAdmin.register SentMessage do
  menu parent: :users, priority: 2

  index do
    selectable_column
    column :action_name
    column :to
    column :sent_at
    column :message_identifier
    actions dropdown: true
  end

  filter :created_at
  filter :updated_at
  filter :action_name
  filter :to
  filter :sent_at
  filter :message_identifier
  permit_params :action_name, :to, :sent_at, :message_identifier, :last_event, :last_event_at
end
