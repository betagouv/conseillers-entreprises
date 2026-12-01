class ApplicationMailer < ActionMailer::Base
  SENDER_EMAIL = ENV['APPLICATION_MARKETING_EMAIL']
  REPLY_TO_EMAIL = ENV['APPLICATION_EMAIL']
  SENDER = -> { "#{I18n.t('app_name')} <#{SENDER_EMAIL}>" }
  REPLY_TO = -> { "#{I18n.t('app_name')} <#{REPLY_TO_EMAIL}>" }
  default from: SENDER, reply_to: REPLY_TO, 'X-Encryption': 'TLS'

  helper :mailto

  layout 'mailers'

  before_deliver :flag_sandbox, if: -> { ENV['DEVELOPMENT_USE_BREVO'] }

  private

  def flag_sandbox
    headers['X-Sib-Sandbox'] = 'drop'
  end
end
