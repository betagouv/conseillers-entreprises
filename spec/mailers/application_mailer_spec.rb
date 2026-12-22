require 'rails_helper'

describe ApplicationMailer do
  describe '#trace' do
    it do
      need = create(:need, visitee: create(:contact, full_name: 'John Doe', email: 'test@example.com'))
      CompanyMailer.satisfaction(need).deliver_now

      sent_message = SentMessage.last
      expect(sent_message).not_to be_nil
      expect(sent_message.to).to eq 'test@example.com'
      expect(sent_message.action_name).to eq 'company_mailer#satisfaction'
    end
  end
end
