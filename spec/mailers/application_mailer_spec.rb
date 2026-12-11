require 'rails_helper'

describe ApplicationMailer do
  describe '#trace' do
    it do
      solicitation = create(:solicitation, email: 'test@test.com')
      CompanyMailer.confirmation_solicitation(solicitation).deliver_now

      sent_message = SentMessage.last
      expect(sent_message).not_to be_nil
      expect(sent_message.to).to eq 'test@test.com'
      expect(sent_message.action_name).to eq 'company_mailer#confirmation_solicitation'
    end
  end
end
