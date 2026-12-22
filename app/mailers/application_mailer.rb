class ApplicationMailer < ActionMailer::Base
  SENDER_EMAIL = ENV['APPLICATION_MARKETING_EMAIL']
  REPLY_TO_EMAIL = ENV['APPLICATION_EMAIL']
  SENDER = -> { "#{I18n.t('app_name')} <#{SENDER_EMAIL}>" }
  REPLY_TO = -> { "#{I18n.t('app_name')} <#{REPLY_TO_EMAIL}>" }
  default from: SENDER, reply_to: REPLY_TO, 'X-Encryption': 'TLS'

  helper :mailto

  layout 'mailers'

  before_deliver :flag_sandbox, if: -> { ENV['DEVELOPMENT_USE_BREVO'] }
  after_deliver :trace_message

  private

  def flag_sandbox
    headers['X-Sib-Sandbox'] = 'drop'
  end

  def trace_message
    return unless headers['To'].present? && headers['Date'].present? && headers['Message-Id'].present?

    address = Mail::Address.new(headers["To"].to_s).address # extract the raw email from the To field
    SentMessage.create!(
      action_name: "#{self.controller_path}##{self.action_name}",
      to: address,
      sent_at: headers['Date'].date_time,
      message_identifier: headers['Message-Id']
    )
  end
end
