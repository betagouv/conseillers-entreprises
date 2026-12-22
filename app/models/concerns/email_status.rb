module EmailStatus
  extend ActiveSupport::Concern

  included do
    has_many :sent_messages, primary_key: 'email', foreign_key: 'to',
            inverse_of: self.model_name.plural

    has_one :last_sent_message,
            -> { order(:to, last_event_at: :desc) },
            class_name: 'SentMessage', primary_key: 'email', foreign_key: 'to',
            inverse_of: self.model_name.plural

    # The objects whose last_sent_message is currently failing
    scope :email_in_error, -> do
      # Use the SentMessage.last_sent_messages scope as a CTA to only load the last event for each email,
      # and call this “sent_messages” so that the regular `joins` uses it as if it were the actual table.
      with(sent_messages: SentMessage.last_sent_messages)
        .joins(:last_sent_message)
        .merge(SentMessage.in_error)
    end
  end

  def known_email_status
    last_sent_message&.status
  end
end
