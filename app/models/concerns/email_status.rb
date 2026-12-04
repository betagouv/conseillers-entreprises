module EmailStatus
  extend ActiveSupport::Concern

  included do
    has_many :sent_messages, primary_key: 'email', foreign_key: 'to',
            inverse_of: self.model_name.plural

    has_one :last_sent_message,
            -> { order(:to, last_event_at: :desc) },
            class_name: 'SentMessage', primary_key: 'email', foreign_key: 'to',
            inverse_of: self.model_name.plural
  end

  def known_email_status
    last_sent_message&.status
  end
end
