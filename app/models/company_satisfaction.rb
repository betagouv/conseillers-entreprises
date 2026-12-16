# == Schema Information
#
# Table name: company_satisfactions
#
#  id                       :bigint(8)        not null, primary key
#  comment                  :text
#  contacted_by_expert      :boolean          not null
#  outcome_discover_support :boolean
#  outcome_help_choice      :boolean
#  outcome_other            :boolean
#  outcome_start_action     :boolean
#  useful_exchange          :boolean          not null
#  created_at               :datetime         not null
#  updated_at               :datetime         not null
#  need_id                  :bigint(8)        not null
#
# Indexes
#
#  index_company_satisfactions_on_need_id  (need_id)
#
# Foreign Keys
#
#  fk_rails_...  (need_id => needs.id)
#
class CompanySatisfaction < ApplicationRecord
  OUTCOMES = %i[outcome_discover_support outcome_start_action outcome_help_choice outcome_other].freeze

  belongs_to :need, inverse_of: :company_satisfaction

  has_one :diagnosis, through: :need, inverse_of: :company_satisfactions
  has_one :solicitation, through: :diagnosis, inverse_of: :company_satisfactions
  has_one :landing, through: :solicitation, inverse_of: :solicitations
  has_one :landing_subject, through: :solicitation, inverse_of: :solicitations
  has_one :subject, through: :need, inverse_of: :needs
  has_one :theme, through: :need, source: :theme
  has_many :matches, through: :need, inverse_of: :need
  has_many :experts, through: :matches, source: :expert
  has_many :antennes, through: :experts, source: :antenne
  has_one :facility, through: :need, inverse_of: :needs

  has_many :shared_satisfactions, inverse_of: :company_satisfaction, dependent: :destroy
  has_many :shared_satisfaction_users, through: :shared_satisfactions, source: :user
  has_many :shared_satisfaction_experts, -> { distinct }, through: :shared_satisfactions, source: :expert

  # Satisfaction pour les MER avec aide proposée
  has_many :done_matches, -> { status_done }, class_name: 'Match', through: :need, inverse_of: :need, source: :matches
  has_many :done_experts, class_name: 'Expert', through: :done_matches, source: :expert
  has_many :done_users, class_name: 'User', through: :done_experts, source: :users
  has_many :done_antennes, class_name: 'Antenne', through: :done_experts, source: :antenne
  has_many :done_institutions, class_name: 'Institution', through: :done_antennes, source: :institution

  validates :contacted_by_expert, :useful_exchange, inclusion: { in: [true, false] }
  validates_associated :shared_satisfactions

  scope :solicitation_mtm_campaign_i_cont, -> (query) {
    joins(:solicitation).merge(Solicitation.mtm_campaign_i_cont(query))
  }

  scope :solicitation_mtm_campaign_eq, -> (query) {
    joins(:solicitation).merge(Solicitation.mtm_campaign_eq(query))
  }

  scope :solicitation_mtm_campaign_i_start, -> (query) {
    joins(:solicitation).merge(Solicitation.mtm_campaign_i_start(query))
  }

  scope :solicitation_mtm_campaign_i_end, -> (query) {
    joins(:solicitation).merge(Solicitation.mtm_campaign_i_end(query))
  }

  scope :solicitation_mtm_kwd_i_cont, -> (query) {
    joins(:solicitation).merge(Solicitation.mtm_kwd_i_cont(query))
  }

  scope :solicitation_mtm_kwd_eq, -> (query) {
    joins(:solicitation).merge(Solicitation.mtm_kwd_eq(query))
  }

  scope :solicitation_mtm_kwd_i_start, -> (query) {
    joins(:solicitation).merge(Solicitation.mtm_kwd_i_start(query))
  }

  scope :solicitation_mtm_kwd_i_end, -> (query) {
    joins(:solicitation).merge(Solicitation.mtm_kwd_i_end(query))
  }

  scope :shared, -> { joins(:shared_satisfactions) }
  scope :not_shared, -> { where.missing(:shared_satisfactions) }

  scope :shared_eq, -> (query) do
    return self unless ['shared', 'not_shared'].include?(query)
    self.send(query)
  end

  scope :with_comment_eq, -> (query) {
    query == 'with_comment' ? where.not(comment: "") : where(comment: "")
  }

  scope :outcomes_in, -> (*outcomes) {
    where(outcomes.index_with(true))
  }

  scope :facility_region_eq, -> (region_code) {
    joins(:facility).merge(Facility.by_region(region_code))
  }

  def outcomes = OUTCOMES.filter { self[it] }

  # Partage aux conseillers
  #
  def share # rubocop:disable Naming/PredicateMethod
    done_experts.active.find_each do |done_expert|
      done_expert.users.active.find_each{ |user| self.shared_satisfactions.where(user: user).first_or_create(expert: done_expert) }
      expert_antenne = done_expert.antenne
      expert_antenne.managers.active.each{ |manager| self.shared_satisfactions.where(user: manager).first_or_create(expert: done_expert) }
      share_with_higher_manager(done_expert, expert_antenne)
    end
    return true if self.valid?
    self.shared_satisfactions.map{ |shared_satisfaction| shared_satisfaction.errors.full_messages.to_sentence }.uniq.each do |error|
      self.errors.add(:base, error)
    end
    false
  end

  def share_with_higher_manager(e, antenne)
    if antenne.parent_antenne.present?
      antenne.parent_antenne.managers.active.each do |u|
        u.with_lock { self.shared_satisfactions.where(user: u).first_or_create(expert: e) }
      end
      share_with_higher_manager(e, antenne.parent_antenne)
    end
  end

  def shared # rubocop:disable Naming/PredicateMethod
    shared_satisfactions.any?
  end

  def self.ransackable_scopes(auth_object = nil)
    %w[
      solicitation_mtm_campaign_i_cont solicitation_mtm_campaign_eq solicitation_mtm_campaign_i_start solicitation_mtm_campaign_i_end
      solicitation_mtm_kwd_i_cont solicitation_mtm_kwd_eq solicitation_mtm_kwd_i_start solicitation_mtm_kwd_i_end
      shared_eq experts_id_eq with_comment_eq outcomes_in facility_region_eq
    ]
  end

  def self.ransackable_attributes(auth_object = nil)
    ["comment", "contacted_by_expert", "created_at", "id", "id_value", "need_id", "updated_at", "useful_exchange"]
  end

  def self.ransackable_associations(auth_object = nil)
    [
      "done_antennes", "done_experts", "done_institutions", "done_matches", "landing",
      "landing_subject", "matches", "need", "diagnosis", "solicitation", "subject", "theme", "facility", "experts", "antennes"
    ]
  end
end
