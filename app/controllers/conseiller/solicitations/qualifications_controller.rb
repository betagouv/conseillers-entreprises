class Conseiller::Solicitations::QualificationsController < ApplicationController
  def update
    solicitation = Solicitation.find(params.expect(:solicitation_id))
    authorize solicitation, :update?
    qualification = solicitation.qualification or raise ActiveRecord::RecordNotFound
    if qualification.update(params.expect(qualification: [:feedback]).merge(author: current_user))
      flash.notice = t('.saved')
    else
      flash.alert = qualification.errors.full_messages.to_sentence
    end
    redirect_back_or_to [:conseiller, solicitation]
  end
end
