require 'rails_helper'

RSpec.describe ApiConsumption::Models::Facility::ApiRechercheEntreprises do
  describe 'naf' do
    let(:facility) { described_class.new("activite_principale" => "62.02A", "activite_principale_naf25" => naf25) }

    context 'with a NAF 2025 code' do
      let(:naf25) { "62.20G" }

      it 'uses the NAF 2025 code' do
        expect(facility.naf_code_complet).to eq "62.20G"
        expect(facility.naf_libelle).to eq NafCode.level2_libelle("6220G")
      end
    end

    context 'without NAF 2025 code' do
      let(:naf25) { nil }

      it 'keeps the NAF rév. 2 code' do
        expect(facility.naf_code_complet).to eq "62.02A"
        expect(facility.naf_libelle).to eq NafCode.level2_libelle("6202A")
      end
    end
  end
end
