require 'rails_helper'

RSpec.describe ApiConsumption::Models::Company::ApiEntreprise do
  describe 'new' do
    let!(:api_model) { described_class.new(params) }

    context 'without params' do
      let(:params) { nil }

      it 'fails silently' do
        expect{ api_model }.not_to raise_error
      end
    end
  end

  describe 'naf' do
    let(:naf_rev2) { { "code" => "10.71C", "nomenclature" => "NAFRev2", "libelle" => "Boulangerie et boulangerie-pâtisserie" } }
    let(:company) { described_class.new("activite_principale" => activite_principale, "activite_principale_naf_rev2" => naf_rev2) }

    context 'with an active company' do
      let(:activite_principale) { { "code" => "95.31G", "nomenclature" => "NAF2025", "libelle" => "Réparation et entretien de véhicules automobiles légers (moins de 3,5 tonnes)" } }

      it 'uses the NAF 2025 code' do
        expect(company.naf_code).to eq "9531G"
        expect(company.naf_libelle).to eq "Réparation et entretien de véhicules automobiles légers (moins de 3,5 tonnes)"
      end
    end

    context 'with a closed company, which has no NAF 2025 code' do
      let(:activite_principale) { { "code" => nil, "nomenclature" => "NAF2025", "libelle" => "non référencé" } }

      it 'keeps the NAF rév. 2 code' do
        expect(company.naf_code).to eq "1071C"
        expect(company.naf_libelle).to eq "Boulangerie et boulangerie-pâtisserie"
      end
    end

    context 'without any known code' do
      let(:activite_principale) { { "code" => nil, "nomenclature" => "NAF2025", "libelle" => "non référencé" } }
      let(:naf_rev2) { nil }

      it 'has no code' do
        expect(company.naf_code).to be_nil
        expect(company.naf_libelle).to eq "non référencé"
      end
    end
  end
end
