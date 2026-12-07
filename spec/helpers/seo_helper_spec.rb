require 'rails_helper'

describe SeoHelper do
  describe '#temoignage_article_schema' do
    subject(:schema) { helper.temoignage_article_schema(temoignage: temoignage, image: '/temoignages_experts/banque_de_france.jpeg') }

    let(:temoignage) do
      TemoignagesExperts::Temoignage.new(
        title: 'Comment la Banque de France vous accompagne dès les premières inquiétudes de trésorerie ?',
        subtitle: 'J’écoute les chefs d’entreprise pour les orienter au mieux.',
        institution: 'Banque de France',
        expert: 'Dupond Dupont',
        publication_date: Date.new(2026, 6, 11),
        initial_publication_date: Date.new(2024, 12, 5),
        landing_subject: 'tresorerie',
        mtm_kwd: 'article-bdf',
        voir_aussi: []
      )
    end

    it 'is an Article carrying the testimonial content' do
      expect(schema).to include(
        '@type': 'Article',
        headline: 'Comment la Banque de France vous accompagne dès les premières inquiétudes de trésorerie ?',
        description: 'J’écoute les chefs d’entreprise pour les orienter au mieux.',
        image: '/temoignages_experts/banque_de_france.jpeg',
        inLanguage: 'fr-FR'
      )
    end

    it 'is about the interviewed advisor as a Person working for the institution' do
      expect(schema[:about]).to include(
        '@type': 'Person',
        name: 'Dupond Dupont',
        worksFor: { '@type': 'GovernmentOrganization', name: 'Banque de France' }
      )
    end

    context 'with a solicitation action url' do
      subject(:schema) do
        helper.temoignage_article_schema(temoignage: temoignage, image: '/img.jpeg', action_url: 'http://test.host/aide-entreprise/accueil/demande/tresorerie')
      end

      it 'exposes a CommunicateAction targeting the subject-specific solicitation form' do
        expect(schema[:potentialAction]).to eq(
          '@type': 'CommunicateAction',
          name: 'Échanger avec un conseiller',
          target: { '@type': 'EntryPoint', urlTemplate: 'http://test.host/aide-entreprise/accueil/demande/tresorerie' }
        )
      end
    end

    context 'with "voir aussi" links' do
      let(:temoignage) do
        TemoignagesExperts::Temoignage.new(
          title: 'T', subtitle: 'S', institution: 'Banque de France', expert: 'Dupond Dupont',
          publication_date: Date.new(2026, 6, 11), initial_publication_date: Date.new(2024, 12, 5),
          landing_subject: 'tresorerie', mtm_kwd: 'article-bdf',
          voir_aussi: [
            { name: 'Réagir aux premières difficultés', url: 'https://entreprendre.service-public.gouv.fr/vosdroits/N32550' },
            { name: 'Éviter la cessation des paiements', url: 'https://entreprendre.service-public.gouv.fr/vosdroits/N32476' }
          ]
        )
      end

      it 'cites each "voir aussi" resource as a related CreativeWork' do
        expect(schema[:citation]).to eq([
          { '@type': 'CreativeWork', name: 'Réagir aux premières difficultés', url: 'https://entreprendre.service-public.gouv.fr/vosdroits/N32550' },
          { '@type': 'CreativeWork', name: 'Éviter la cessation des paiements', url: 'https://entreprendre.service-public.gouv.fr/vosdroits/N32476' }
        ])
      end
    end
  end

  describe '#temoignages_list_schema' do
    subject(:schema) { helper.temoignages_list_schema(temoignages: temoignages) }

    let(:temoignages) do
      {
        banque_de_france: TemoignagesExperts::Temoignage.new(
          title: 'Comment la Banque de France vous accompagne ?',
          subtitle: 'J’écoute les chefs d’entreprise.',
          institution: 'Banque de France',
          expert: 'Dupond Dupont',
          publication_date: Date.new(2026, 6, 11),
          initial_publication_date: Date.new(2024, 12, 5),
          landing_subject: 'tresorerie', mtm_kwd: 'a', voir_aussi: []
        ),
        douanes: TemoignagesExperts::Temoignage.new(
          title: 'Comment les douanes accompagnent l’export ?',
          subtitle: 'Nous levons les freins à l’international.',
          institution: 'Douanes',
          expert: 'Jean Valjean',
          publication_date: Date.new(2026, 1, 1),
          initial_publication_date: Date.new(2025, 1, 1),
          landing_subject: 'export', mtm_kwd: 'b', voir_aussi: []
        )
      }
    end

    it 'is an ItemList counting every testimonial' do
      expect(schema).to include('@type': 'ItemList', numberOfItems: 2)
    end

    it 'lists each testimonial as an Article ListItem pointing to its page' do
      first = schema[:itemListElement].first
      expect(first).to include('@type': 'ListItem', position: 1)
      expect(first[:item]).to include(
        '@type': 'Article',
        '@id': "#{helper.temoignages_expert_url(:banque_de_france)}#article",
        url: helper.temoignages_expert_url(:banque_de_france),
        image: helper.image_url('temoignages_experts/banque_de_france.jpeg'),
        headline: 'Comment la Banque de France vous accompagne ?'
      )
    end

    it 'keeps the interview modeling on each item: authored by the org, about the interviewed Person' do
      item = schema[:itemListElement].first[:item]
      expect(item[:author]).to eq('@id': "#{helper.root_url}#organization")
      expect(item[:about]).to include(
        '@type': 'Person',
        name: 'Dupond Dupont',
        worksFor: { '@type': 'GovernmentOrganization', name: 'Banque de France' }
      )
    end
  end

  describe '#temoignage_entreprise_article_schema' do
    subject(:schema) do
      helper.temoignage_entreprise_article_schema(temoignage: temoignage, action_url: 'http://test.host/aide-entreprise/accueil/demande/se-former-en-tant-que-dirigeant-e')
    end

    let(:temoignage) { TemoignagesEntreprises.data[:'financer-formation-estheticienne-independante'] }

    it 'is an Article titled with the business leader question' do
      expect(schema).to include(
        '@type': 'Article',
        headline: "Comment financer une formation professionnelle lorsque l'on est esthéticienne indépendante ?",
        datePublished: Date.new(2026, 12, 9).in_time_zone.iso8601,
        inLanguage: 'fr-FR',
        author: { '@id': "#{helper.root_url}#organization" }
      )
      expect(schema[:description]).to start_with('Fatima Aidoudi est esthéticienne depuis plus de 10 ans')
    end

    it 'does not nest the quote, which is a review of the service, not of the article' do
      expect(schema).not_to have_key(:review)
    end

    it 'exposes the call back action of the page' do
      expect(schema[:potentialAction]).to eq(
        '@type': 'CommunicateAction',
        name: 'Être rappelé pour mon besoin',
        target: { '@type': 'EntryPoint', urlTemplate: 'http://test.host/aide-entreprise/accueil/demande/se-former-en-tant-que-dirigeant-e' }
      )
    end
  end

  describe '#temoignages_entreprises_list_schema' do
    subject(:schema) { helper.temoignages_entreprises_list_schema(temoignages: TemoignagesEntreprises.data) }

    it 'is an ItemList counting every testimonial' do
      expect(schema).to include('@type': 'ItemList', numberOfItems: TemoignagesEntreprises.data.size)
    end

    it 'lists each testimonial as an Article pointing to its page' do
      key = TemoignagesEntreprises.data.keys.first
      expect(schema[:itemListElement].first).to include('@type': 'ListItem', position: 1)
      expect(schema[:itemListElement].first[:item]).to include(
        '@type': 'Article',
        '@id': "#{helper.temoignages_entreprise_url(key)}#article",
        url: helper.temoignages_entreprise_url(key),
        headline: TemoignagesEntreprises.data[key].title
      )
    end
  end

  describe '#solicitation_examples_schema' do
    subject(:schema) { helper.solicitation_examples_schema(name: name, description: 'Description', cases: cases) }

    let(:name) { 'Exemples d’entreprises accompagnées' }
    let(:cases) do
      [
        { title: 'Boulangerie : TVA', text: "Bonjour,\nJe souhaiterais des conseils sur la TVA" },
        { title: 'Traiteur : mécénat', text: 'Bonjour' }
      ]
    end

    it 'is an ItemList counting every example' do
      expect(schema).to include('@type': 'ItemList', name: name, numberOfItems: 2)
    end

    it 'belongs to the current web page' do
      expect(schema[:isPartOf]).to eq('@id': 'http://test.host#webpage')
    end

    it 'lists each example as a Question asked about the service' do
      expect(schema[:itemListElement].first).to eq(
        '@type': 'ListItem',
        position: 1,
        item: {
          '@type': 'Question',
          name: 'Boulangerie : TVA',
          text: "Bonjour,\nJe souhaiterais des conseils sur la TVA",
          inLanguage: 'fr-FR',
          about: { '@id': 'http://test.host/#service' }
        }
      )
    end
  end
end
