require 'rails_helper'

RSpec.describe Conseiller::Solicitations::QualificationsController do
  login_admin

  describe 'PATCH #update' do
    let(:feedback_params) { { feedback: 'Le besoin est clair au téléphone' } }

    subject(:request) { patch :update, params: { solicitation_id: solicitation.id, qualification: feedback_params } }

    context 'when the solicitation has a qualification' do
      let(:solicitation) { create(:qualification, :stop).solicitation }

      it 'saves the feedback and its author' do
        request

        expect(solicitation.qualification.reload).to have_attributes(
          feedback: 'Le besoin est clair au téléphone',
          author: current_user
        )
        expect(response).to redirect_to conseiller_solicitation_path(solicitation)
      end
    end

    context 'when the solicitation has no qualification' do
      let(:solicitation) { create :solicitation }

      it { expect { request }.to raise_error ActiveRecord::RecordNotFound }
    end
  end
end
