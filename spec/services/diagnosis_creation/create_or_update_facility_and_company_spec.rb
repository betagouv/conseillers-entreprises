require 'rails_helper'
require 'api_helper'

describe DiagnosisCreation::CreateOrUpdateFacilityAndCompany do
  let!(:opco) { create :institution, :opco, siren: "851296632", france_competence_code: "03" }
  let(:siret) { '41816609600051' }
  let(:siren) { siret[0..8] }
  let(:token) { '1234' }
  let(:searched_month) { Time.zone.now.months_ago(2).strftime("%m") }
  let(:searched_year) { Time.zone.now.months_ago(2).year }

  let(:suffix_url) { "context=PlaceDesEntreprises&object=PlaceDesEntreprises&recipient=13002526500013" }
  let(:entreprise_url) { "https://entreprise.api.gouv.fr/v4/insee/sirene/unites_legales/#{siren}?#{suffix_url}" }
  let(:effectif_entreprise_url) { "https://entreprise.api.gouv.fr/v3/gip_mds/unites_legales/#{siren}/effectifs_annuels/#{1.year.ago.year}?#{suffix_url}" }
  let(:mandataires_url) { "https://entreprise.api.gouv.fr/v3/infogreffe/rcs/unites_legales/#{siren}/mandataires_sociaux?#{suffix_url}" }
  let(:etablissement_url) { "https://entreprise.api.gouv.fr/v4/insee/sirene/etablissements/#{siret}?#{suffix_url}" }
  let(:effectif_etablissement_url) { "https://entreprise.api.gouv.fr/v3/gip_mds/etablissements/#{siret}/effectifs_mensuels/#{searched_month}/annee/#{searched_year}?#{suffix_url}" }
  let(:rne_companies_url) { "https://registre-national-entreprises.inpi.fr/api/companies/#{siren}" }
  let(:france_competence_url) { "https://api.francecompetences.fr/siropartfc/v1/api/partenaire/#{siret}" }
  let(:recherche_entreprise_url) { "https://recherche-entreprises.api.gouv.fr/search?mtm_campaign=conseillers-entreprises&q=#{siret}" }

  describe 'call' do
    before do
      ENV['API_ENTREPRISE_TOKEN'] = token
      authorize_rne_token
      authorize_france_competence_token
      stub_request(:get, entreprise_url).to_return(body: file_fixture('api_entreprise_entreprise.json'))
      stub_request(:get, effectif_entreprise_url).to_return(body: file_fixture('api_entreprise_effectifs_entreprise.json'))
      stub_request(:get, mandataires_url).to_return(body: file_fixture('api_entreprise_mandataires_sociaux.json'))
      stub_request(:get, etablissement_url).to_return(body: file_fixture('api_entreprise_etablissement.json'))
      stub_request(:get, effectif_etablissement_url).to_return(body: file_fixture('api_entreprise_effectifs_etablissement.json'))
      stub_request(:get, rne_companies_url).to_return(body: file_fixture('api_rne_companies.json'))
      stub_request(:get, recherche_entreprise_url).to_return(body: file_fixture('api_recherche_entreprises_search_siret.json'))
      stub_france_competence_siret(france_competence_url, file_fixture('api_france_competence_siret.json'))
    end

    context 'first call' do
      before do
        described_class.new(siret).call
      end

      it 'sets company and facility' do
        company = Company.last
        facility = Facility.last
        expect(company.siren).to eq siren
        expect(company.legal_form_code).to eq '5710'
        expect(company.code_effectif).to eq '41'
        expect(company.forme_exercice).to eq 'COMMERCIALE'

        expect(facility.reload.siret).to eq siret
        expect(facility.insee_code).to eq '75102'
        expect(facility.naf_code).to eq '6220G'
        expect(facility.code_effectif).to eq '41'
        expect(facility.opco).to eq opco
        expect(facility.readable_locality).to eq '75002 PARIS 2'
        expect(facility.nature_activites).to eq ["COMMERCIALE"]
        expect(facility.nafa_codes).to eq []
      end
    end

    context 'two calls' do
      it 'does not duplicate Company or Facility' do
        described_class.new(siret).call
        described_class.new(siret).call

        expect(Company.count).to eq 1
        expect(Facility.count).to eq 1
      end
    end

    context 'when the facility already exists with a NAF rév. 2 code' do
      let!(:facility) do
        create :facility, siret: siret, naf_code: '6202A', naf_code_a10: 'JZ', naf_libelle: 'Conseil en systèmes et logiciels informatiques'
      end

      it 'switches an active facility to its NAF 2025 code' do
        described_class.new(siret).call

        expect(facility.reload.naf_code).to eq '6220G'
        expect(facility.naf_code_a10).to eq NafCode.code_a10('6220G')
      end

      it 'keeps the NAF rév. 2 code of a closed facility' do
        response = JSON.parse(file_fixture('api_entreprise_etablissement.json').read)
        response['data']['activite_principale'].merge!('code' => nil, 'libelle' => 'non référencé')
        stub_request(:get, etablissement_url).to_return(body: response.to_json)

        described_class.new(siret).call

        expect(facility.reload.naf_code).to eq '6202A'
        expect(facility.naf_code_a10).to eq 'JZ'
        expect(facility.naf_libelle).to eq 'Conseil en systèmes et logiciels informatiques'
      end
    end

    context 'when API requests fail (fallback behavior)' do
      let(:fallback_name) { 'Ma Nouvelle Entreprise' }
      let(:fallback_insee) { '13055' }

      before do
        stub_request(:get, entreprise_url).to_return(status: 404, body: '{"erreur": "Not Found"}')
        stub_request(:get, etablissement_url).to_return(status: 404, body: '{"erreur": "Not Found"}')
      end

      it 'falls back to local options and records API warnings without raising blocking errors' do
        result = described_class.new(
          siret,
          {
            fallback_name: fallback_name,
            fallback_insee_code: fallback_insee
          }
        ).call

        expect(result[:errors][:unreachable_apis]).to be_present
        expect(result[:facility]).to be_persisted
        expect(result[:facility].company.name).to eq fallback_name
        expect(result[:facility].insee_code).to eq fallback_insee
      end

      it 'uses I18n translation as default fallback name if fallback_name is not provided' do
        result = described_class.new(
          siret,
          {
            fallback_insee_code: fallback_insee
          }
        ).call

        expect(result[:facility].company.name).to eq "Entreprise (SIREN: #{siren})"
      end

      it 're-raises the API error if fallback_insee_code is not present' do
        expect do
          described_class.new(siret).call
        end.to raise_error(Api::TechnicalError)
      end
    end
  end
end
