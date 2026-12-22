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
    unknown: [nil, '', 'requests', 'delivered', 'loadedByProxy', 'deferred'],
    ko: %w[invalid blocked error],
    warning: %w[hardBounces softBounces spam unsubscribed],
    ok: %w[opened clicks]
  }

  # scopes
  # Create a scope for each status
  STATUSES.each do |status, events|
    scope status, -> { where(last_event: events) }
  end
  # and a more general “ko or warning” scope
  scope :in_error, -> { where(last_event: STATUSES[:ko] + STATUSES[:warning]) }

  # return only the last event for each email
  scope :last_sent_messages, -> do
    select('DISTINCT ON ("sent_messages"."to") "sent_messages".*')
      .order(:to, last_event_at: :desc)
      .where.not(last_event_at: nil)
  end

  ## Relations
  # dynamic relations on email; see also the inverse relations in EmailStatus.
  has_many :contacts, primary_key: 'to', foreign_key: 'email', inverse_of: :last_sent_message
  has_many :users, primary_key: 'to', foreign_key: 'email', inverse_of: :last_sent_message
  has_many :experts, primary_key: 'to', foreign_key: 'email', inverse_of: :last_sent_message
  has_many :solicitations, primary_key: 'to', foreign_key: 'email', inverse_of: :last_sent_message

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

  ## Refresh from Brevo
  #
  def self.refresh
    # Note: the Brevo API returns the last 2500 events by default.
    # If we were to send more than 2500 emails in 5 minutes (cf refresh_sent_messages in clockwork.rb)
    # we would miss some events.
    # The alternative would be use the :pagination param, or to increase :limit. 2500 seems large enough for now.
    report = brevo_api.get_email_event_report(days: 1, sort: 'desc')
    events = report.events.map{ |event| [event.message_id, event.event, event.date] }

    self.update_events(events)
  end

  def self.update_events(events)
    return if events.empty?

    values = events.map{ |event| sanitize_sql(["(?,?,?)", *event]) }
    SentMessage.update_all(<<~SQLFRAGMENT.squish
      last_event = events.event,
      last_event_at = events.date::timestamp with time zone,
      updated_at = CURRENT_TIMESTAMP
      FROM ( VALUES #{values.join(',')}) AS events (message_identifier, event, date)
      WHERE	sent_messages.message_identifier = events.message_identifier
    SQLFRAGMENT
                          )
  end

  def self.brevo_api
    @brevo_api ||= begin
      config = Brevo::Configuration.new
      config.api_key['api-key'] = ENV['BREVO_API_KEY']
      config.debugging = true
      Brevo::TransactionalEmailsApi.new(Brevo::ApiClient.new(config))
    end
  end

  class RefreshJob < ApplicationJob
    queue_as :low_priority

    def perform = SentMessage.refresh
  end

  ## Cleanup
  #
  HISTORY_RANGE = -> { 1.month.ago.. }

  def self.cleanup
    self.where.not(created_at: HISTORY_RANGE.call).delete_all
  end

  class Cleanup < ApplicationJob
    queue_as :low_priority

    def perform = SentMessage.cleanup
  end
end
