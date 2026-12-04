require 'rails_helper'

RSpec.describe EmailStatus do
  let!(:contact_1) { create(:contact, email: 'marie@example.com') }
  let!(:contact_2) { create(:contact, email: 'michel@example.com') }
  let!(:message_1) { create(:sent_message, to: 'marie@example.com') }
  let!(:message_2) { create(:sent_message, to: 'marie@example.com') }
  let!(:message_3) { create(:sent_message, to: 'roger@example.com') }

  describe 'associations' do
    it do
      expect(contact_1.sent_messages).to contain_exactly(message_1, message_2)
      expect(contact_2.sent_messages).to be_empty
      expect(message_1.contacts).to contain_exactly(contact_1)
      expect(message_2.contacts).to contain_exactly(contact_1)
      expect(message_3.contacts).to be_empty
    end
  end

  describe '#known_email_status' do
    let!(:contact_1) { create(:contact, email: 'marie@example.com') }
    let!(:message_1) { create(:sent_message, to: 'marie@example.com', last_event: 'delivered', last_event_at: 2.days.ago) }
    let!(:message_2) { create(:sent_message, to: 'marie@example.com', last_event: 'opened', last_event_at: 1.day.ago) }

    it do
      expect(contact_1.known_email_status).to eq :ok
    end
  end
end
