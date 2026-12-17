require 'rails_helper'

RSpec.describe NafCode do
  describe 'naf_libelle' do
    subject { described_class.naf_libelle(naf_code, level) }

    context 'valid code no level' do
      subject { described_class.naf_libelle(naf_code) }

      let(:naf_code) { 'GI' }

      it{ is_expected.to eq 'Commerce de gros et de détail, transports, hébergement et restauration' }
    end

    context 'valid code with level' do
      let(:naf_code) { '16' }
      let(:level) { 'level2' }

      it{ is_expected.to eq 'Travail du bois et fabrication d’articles en bois et en liège, à l’exception des meubles ; fabrication d’articles en vannerie et sparterie' }
    end

    context 'nil code' do
      let(:naf_code) { nil }
      let(:level) { nil }

      it{ is_expected.to eq 'Données manquantes' }
    end
  end

  describe 'level2_libelle' do
    subject { described_class.level2_libelle(naf_code) }

    context 'NAF rév. 2 code' do
      let(:naf_code) { '4611Z' }

      it{ is_expected.to eq 'Commerce de gros, à l’exception des automobiles et des motocycles' }
    end

    context 'NAF rév. 2 division absent from NAF 2025' do
      let(:naf_code) { '4511Z' }

      it{ is_expected.to eq 'Commerce et réparation d’automobiles et de motocycles' }
    end

    context 'NAF 2025 code' do
      let(:naf_code) { '4611Y' }

      it{ is_expected.to eq 'Commerce de gros' }
    end

    context 'NAF 2025 code with a dot' do
      let(:naf_code) { '46.11Y' }

      it{ is_expected.to eq 'Commerce de gros' }
    end

    context 'unknown code' do
      let(:naf_code) { '0000Z' }

      it{ is_expected.to eq 'Code non trouvé' }
    end

    context 'nil code' do
      let(:naf_code) { nil }

      it{ is_expected.to eq 'Données manquantes' }
    end
  end

  describe 'naf2025?' do
    subject { described_class.naf2025?(naf_code) }

    context 'NAF 2025 code' do
      let(:naf_code) { '4611Y' }

      it{ is_expected.to be true }
    end

    context 'NAF 2025 code without NAF rév. 2 predecessor' do
      let(:naf_code) { '4689Y' }

      it{ is_expected.to be true }
    end

    context 'NAF 2025 code with a dot' do
      let(:naf_code) { '46.89Y' }

      it{ is_expected.to be true }
    end

    context 'NAF rév. 2 code' do
      let(:naf_code) { '4611Z' }

      it{ is_expected.to be false }
    end

    context 'nil code' do
      let(:naf_code) { nil }

      it{ is_expected.to be false }
    end
  end

  describe 'naf2025_codes' do
    subject { described_class.naf2025_codes(naf_code) }

    context 'NAF 2025 code' do
      let(:naf_code) { '46.11Y' }

      it{ is_expected.to eq ['4611Y'] }
    end

    context 'NAF rév. 2 code with one successor' do
      let(:naf_code) { '62.02A' }

      it{ is_expected.to eq ['6220G'] }
    end

    context 'NAF rév. 2 code with several successors' do
      let(:naf_code) { '9001Z' }

      it{ is_expected.to eq ['9020Y', '9039G'] }
    end

    context 'unknown code' do
      let(:naf_code) { '0148Z' }

      it{ is_expected.to eq [] }
    end

    context 'nil code' do
      let(:naf_code) { nil }

      it{ is_expected.to eq [] }
    end
  end

  describe 'code_a10' do
    subject { described_class.code_a10 naf_code }

    context 'valid code' do
      let(:naf_code) { '6202A' }

      it{ is_expected.to eq 'JZ' }
    end

    context 'NAF 2025 code' do
      let(:naf_code) { '6220G' }

      it{ is_expected.to eq 'JZ' }
    end

    context 'code starting with zero' do
      let(:naf_code) { '0111Z' }

      it{ is_expected.to eq 'AZ' }
    end

    context 'unknown code' do
      let(:naf_code) { '0000Z' }

      it{ is_expected.to eq 'Code non trouvé' }
    end

    context 'nil code' do
      let(:naf_code) { nil }

      it{ is_expected.to be_nil }
    end

    context 'blank code' do
      let(:naf_code) { "" }

      it{ is_expected.to be_nil }
    end
  end

  describe 'nafa_libelle' do
    subject { described_class.nafa_libelle(nafa_code) }

    context 'valid code no level' do
      let(:nafa_code) { '0162ZP' }

      it{ is_expected.to eq 'Maréchalerie' }
    end

    context 'unknown code' do
      let(:nafa_code) { '9999ZZ' }

      it{ is_expected.to eq 'Code non trouvé' }
    end

    context 'nil code' do
      let(:nafa_code) { nil }

      it{ is_expected.to be_nil }
    end

    context 'blank code' do
      let(:nafa_code) { "" }

      it{ is_expected.to be_nil }
    end

  end
end
