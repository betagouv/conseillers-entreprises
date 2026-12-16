require 'rails_helper'

RSpec.describe SentMessage do
  describe 'scopes' do
    subject{ described_class.ko }

    let(:message_1) { create(:sent_message, last_event: 'invalid') }
    let(:message_2) { create(:sent_message, last_event: 'blocked') }
    let(:message_3) { create(:sent_message, last_event: 'opened') }
    let(:message_4) { create(:sent_message, last_event: 'spam') }

    it do
      is_expected.to contain_exactly(message_1, message_2)
    end
  end

  describe '#status' do
    subject { message.status }

    let(:message) { described_class.new(last_event: last_event) }

    context 'when last_event is set' do
      let(:last_event) { 'opened' }

      it { is_expected.to eq :ok }
    end

    context 'when last_event is nil' do
      let(:last_event) { nil }

      it { is_expected.to eq :unknown }
    end

    context 'when last_event changes' do
      let(:last_event) { 'delivered' }

      it do
        expect(message.status).to eq :unknown # initial state
        message.last_event = 'hardBounces'
        is_expected.to eq :warning
      end
    end
  end

  describe '#update_events' do
    let!(:message1) { create(:sent_message, message_identifier: '1@preexisting', last_event: 'delivered') }
    let!(:message2) { create(:sent_message, message_identifier: '2@preexisting', last_event: 'requests') }
    let!(:message3) { create(:sent_message, message_identifier: '3@preexisting', last_event: 'delivered') }

    let(:events) do
      [
        [message1.message_identifier, 'opened', Time.zone.now],
        [message2.message_identifier, 'blocked', Time.zone.now],
        ['some_other@unknown', 'delivered', Time.zone.now],
      ]
    end

    before { described_class.update_events(events) }

    it do
      expect(message1.reload.last_event).to eq 'opened'
      expect(message2.reload.last_event).to eq 'blocked'
      expect(message3.reload.last_event).to eq 'delivered'
      expect(described_class.exists?(message_identifier: 'some_other@unknown')).to be false
    end
  end

  describe '#cleanup' do
    let!(:message1) { create(:sent_message, created_at: 2.months.ago) }
    let!(:message2) { create(:sent_message, created_at: 1.week.ago) }
    let!(:message3) { create(:sent_message, created_at: Time.zone.now) }

    it do
      expect { described_class.cleanup }.to change(described_class, :count).by(-1)
      expect { message1.reload }.to raise_error(ActiveRecord::RecordNotFound)
      expect { message2.reload }.not_to raise_error(ActiveRecord::RecordNotFound)
      expect { message3.reload }.not_to raise_error(ActiveRecord::RecordNotFound)
    end
  end
end
