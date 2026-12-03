# == Schema Information
#
# Table name: sent_messages
#
#  id                 :bigint(8)        not null, primary key
#  action_name        :string           not null
#  last_event         :string
#  last_event_at      :datetime
#  message_identifier :string           not null
#  sent_at            :string           not null
#  to                 :string           not null
#  created_at         :datetime         not null
#  updated_at         :datetime         not null
#
# Indexes
#
#  index_sent_messages_on_message_identifier  (message_identifier) UNIQUE
#  index_sent_messages_on_to                  (to)
#
class SentMessage < ApplicationRecord
  STATUSES = {
    unknown: [nil, 'requests', 'delivered', 'loadedByProxy', 'deferred'],
    ko: %w[invalid blocked error],
    warning: %w[hardBounces softBounces spam unsubscribed],
    ok: %w[opened clicks]
  }

  # Create a scope for each status
  STATUSES.each do |status, events|
    scope status, -> { where(last_event: events) }
  end

  validates :message_identifier, uniqueness: true

  def status
    @status ||= STATUSES
      .find(-> { :unknown }){ |k, v| v.include?(last_event) }
      .first
  end

  def last_event=(event)
    @status = nil
    super
  end

  def self.ransackable_attributes(auth_object = nil)
    ["created_at", "id", "last_event", "last_event_at", "message_identifier", "sent_at", "to", "action_name", "updated_at"]
  end

  def self.ransackable_associations(auth_object = nil)
    ["contacts", "users", "experts"]
  end
end
