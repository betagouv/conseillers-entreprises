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
end
