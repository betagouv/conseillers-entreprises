require 'rails_helper'

describe 'admin match filters form' do
  login_admin

  shared_examples 'a match filters form' do |resource_name, submit_label|
    let!(:match_filter) { create :match_filter, filtrable_element: owner }

    before { visit "/admin/#{resource_name.to_s.pluralize}/#{owner.to_param}/edit" }

    %i[raw_accepted_naf_codes raw_excluded_naf_codes raw_excluded_insee_codes].each do |filter_field|
      it "renders #{filter_field} exactly once" do
        expect(page.all("textarea[name$='[match_filters_attributes][0][#{filter_field}]']").count).to eq 1
      end
    end

    it 'saves accepted NAF codes' do
      fill_in "#{resource_name}_match_filters_attributes_0_raw_accepted_naf_codes", with: '4711A 4711B 9900Z'
      click_on submit_label

      expect(match_filter.reload.accepted_naf_codes).to eq %w[4711A 4711B 9900Z]
    end
  end

  describe 'antenne' do
    let(:owner) { create :antenne }

    it_behaves_like 'a match filters form', :antenne, 'Modifier ce(tte) Antenne'
  end

  describe 'expert' do
    let(:owner) { create :expert }

    it_behaves_like 'a match filters form', :expert, 'Modifier ce(tte) Expert'
  end

  describe 'institution' do
    let(:owner) { create :institution }

    it_behaves_like 'a match filters form', :institution, 'Modifier ce(tte) Institution'
  end
end
