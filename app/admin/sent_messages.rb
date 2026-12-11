ActiveAdmin.register SentMessage do
  menu parent: :users, priority: 2

  scope :all, default: true
  scope :unknown
  scope :ok, group: :ok
  scope :warning, group: :ko
  scope :ko, group: :ko

  index do
    selectable_column
    column :action_name
    column :to
    column :sent_at
    column :message_identifier
    column :status, sortable: :last_event do |sent_message|
      div safe_join([sent_message.human_attribute_value(:status, context: :admin), sent_message.human_attribute_value(:status)], ' ')

      span "#{l(sent_message.last_event_at, format: :admin)} :" if sent_message.last_event_at.present?
      code sent_message.last_event if sent_message.last_event.present?
    end
    actions dropdown: true
  end

  filter :created_at
  filter :updated_at
  filter :action_name
  filter :to
  filter :sent_at
  filter :message_identifier
  filter :last_event, as: :select, collection: -> { SentMessage::STATUSES.values.flatten }
  filter :last_event_at

  permit_params :action_name, :to, :sent_at, :message_identifier, :last_event, :last_event_at

  action_item :refresh_events, only: :index do
    link_to t("active_admin.sent_messages.refresh"), refresh_events_admin_sent_messages_path, method: :post
  end

  ## Actions
  #
  collection_action :refresh_events, method: :post do
    SentMessage.refresh

    flash.notice = t('active_admin.sent_messages.refreshed')
    redirect_back_or_to admin_root_path
  end
end
