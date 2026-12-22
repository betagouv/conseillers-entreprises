require 'rails_helper'

RSpec.describe EmailStatus do
  describe 'scopes' do
    describe 'email_in_error' do
      subject{ Contact.email_in_error }

      let!(:contact_1) { create(:contact, email: 'test1@test') }
      let!(:contact_2) { create(:contact, email: 'test2@test') }

      before do
        create(:sent_message, to: 'test1@test', last_event: 'softBounces', last_event_at: 2.days.ago)
        create(:sent_message, to: 'test2@test', last_event: 'loadedByProxy', last_event_at: 2.days.ago)
      end

      context 'when test1 is bouncing and test2 is not yet delivered' do
        it { is_expected.to contain_exactly(contact_1) }
      end

      context 'when test1 is opened and test2 is marked as spam' do
        before do
          create(:sent_message, to: 'test1@test', last_event: 'opened', last_event_at: 1.day.ago)
          create(:sent_message, to: 'test2@test', last_event: 'spam', last_event_at: 1.day.ago)
        end

        it { is_expected.to contain_exactly(contact_2) }
      end
    end
  end

  describe 'associations' do
    let!(:contact_1) { create(:contact, email: 'marie@example.com') }
    let!(:contact_2) { create(:contact, email: 'michel@example.com') }
    let!(:message_1) { create(:sent_message, to: 'marie@example.com') }
    let!(:message_2) { create(:sent_message, to: 'marie@example.com') }
    let!(:message_3) { create(:sent_message, to: 'roger@example.com') }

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
