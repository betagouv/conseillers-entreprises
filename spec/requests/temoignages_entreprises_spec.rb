require 'rails_helper'

describe 'Témoignages d’entreprises' do
  def page = Capybara.string(response.body)

  def build_temoignage(**attributes)
    TemoignagesEntreprises::Temoignage.new(
      title: 'Comment financer ma formation ?', theme_label: 'Formation', site_theme: 'recrutement-formation',
      landing: 'accueil', landing_subject: 'former', publication_date: Date.new(2024, 9, 26),
      presentation: "Premier paragraphe.\n\nSecond paragraphe.", quote: '« Merci au service. »',
      author: 'Fatima, esthéticienne',
      essentials: {
        activity: 'Esthéticienne', need: 'Financer une formation', advisors: 'CMA du Val-d’Oise',
        answer: 'Information sur le FAFCEA', follow_up: 'Demande à l’étude'
      },
      cta_title: 'Vous souhaitez financer une formation ?',
      related_title: 'Autres témoignages sur la formation', **attributes
    )
  end

  let(:temoignage_with_partners) do
    build_temoignage(
      title: 'Comment faire face à des difficultés financières ?', author: 'Valérie, sage-femme',
      essentials: {
        activity: 'Sage-femme', need: 'Difficultés après un arrêt de travail',
        advisors: ['Banque de France', 'DDFiP'], reported_delay: 'Rappelée dès le lendemain'
      }
    )
  end
  let(:temoignage_same_theme) { build_temoignage(author: 'Gérard, gérant') }
  let(:temoignage_alone) do
    build_temoignage(author: 'Habi, fondatrice', site_theme: 'contactez-nous', landing: 'contactez-nous', landing_subject: 'agrement-esus')
  end

  before do
    create :landing, slug: 'accueil'
    allow(TemoignagesEntreprises).to receive(:data).and_return(
      'avec-partenaires': temoignage_with_partners, 'meme-theme': temoignage_same_theme, seul: temoignage_alone
    )
  end

  describe 'GET /temoignages-entreprises' do
    before { get '/temoignages-entreprises' }

    it 'shows one card per testimonial linking to its page' do
      expect(page).to have_link('Valérie, sage-femme', href: '/temoignages-entreprises/avec-partenaires')
      expect(page).to have_link('Gérard, gérant', href: '/temoignages-entreprises/meme-theme')
      expect(page).to have_link('Habi, fondatrice', href: '/temoignages-entreprises/seul')
    end

    it 'shows on each card the subject in the theme colour, then the quote, and the need' do
      expect(page).to have_css('.temoignage-card--pink-macaron .fr-card__start > .fr-badge--pink-macaron:first-child + blockquote',
                               text: '« Merci au service. »', count: 2)
      expect(page).to have_css('.temoignage-card--blue-cumulus .fr-badge--blue-cumulus', count: 1)
      expect(page).to have_css('.fr-card__desc', text: 'Difficultés après un arrêt de travail')
    end

    it 'offers one subject filter per site theme, with its number of testimonials' do
      filters = page.find('nav[aria-label="Filtrer par sujet"]')

      expect(filters).to have_link('Tous (3)', href: '/temoignages-entreprises#temoignages-entreprises-list-title')
      expect(filters).to have_link('Recrutement et formation (2)', href: '/temoignages-entreprises?sujet=recrutement-formation#temoignages-entreprises-list-title')
      expect(filters).to have_link('Statut et formalités (1)', href: '/temoignages-entreprises?sujet=contactez-nous#temoignages-entreprises-list-title')
      expect(filters).to have_css('a[aria-current]', count: 1)
      expect(filters).to have_css('a[aria-current="page"].fr-icon-check-line', text: 'Tous')
    end

    it 'describes the testimonials list for search engines and AI tools' do
      json_ld = page.all('script[type="application/ld+json"]', visible: :hidden).map(&:text).join

      expect(json_ld).to include('"@type":"ItemList"')
      expect(json_ld).to include('/temoignages-entreprises/avec-partenaires#article')
    end

    it 'adds the page to the main menu after the advisors page' do
      menu_links = page.all('.fr-nav__list .fr-nav__link').map { it.text.strip }

      expect(menu_links.last(2)).to eq ['Qui sont les conseillers ?', 'Témoignages d’entreprises']
    end
  end

  describe 'GET /temoignages-entreprises?sujet=' do
    it 'shows only the testimonials of the chosen subject' do
      get '/temoignages-entreprises', params: { sujet: 'recrutement-formation' }

      expect(page).to have_css('.fr-card', count: 2)
      expect(page).to have_no_link('Habi, fondatrice')
      expect(page.find('nav[aria-label="Filtrer par sujet"]')).to have_css('a[aria-current="page"]', count: 1, text: 'Recrutement et formation')
    end

    it 'still describes every testimonial for search engines and AI tools' do
      get '/temoignages-entreprises', params: { sujet: 'recrutement-formation' }

      json_ld = page.all('script[type="application/ld+json"]', visible: :hidden).map(&:text).join
      expect(json_ld).to include('/temoignages-entreprises/seul#article')
    end

    it 'shows every testimonial for an unknown subject' do
      get '/temoignages-entreprises', params: { sujet: 'inconnu' }

      expect(page).to have_css('.fr-card', count: 3)
    end
  end

  describe 'GET /temoignages-entreprises/:id' do
    context 'with several partners, a reported delay and related testimonials' do
      before { get '/temoignages-entreprises/avec-partenaires' }

      it 'titles the page with the question' do
        expect(page).to have_css('h1', count: 1, text: 'Comment faire face à des difficultés financières ?')
        expect(page).to have_title(/Comment faire face à des difficultés financières \?/)
      end

      it 'describes the testimonial and its quote for search engines and AI tools' do
        json_ld = page.all('script[type="application/ld+json"]', visible: :hidden).map(&:text).join

        review = JSON.parse(json_ld)['@graph'].find { it['@type'] == 'Review' }

        expect(review).to include('reviewBody' => '« Merci au service. »', 'author' => { '@type' => 'Person', 'name' => 'Valérie, sage-femme' })
        expect(review['itemReviewed']).to eq('@id' => 'http://www.example.com/#organization')
      end

      it 'labels each essential row, in the data order, and lists several advisors' do
        expect(page.all('th[scope=row]').map(&:text)).to eq ['Activité', 'Besoin', 'Conseillers intervenus', 'Délai rapporté']
        expect(page.all('td li').map(&:text)).to eq ['Banque de France', 'DDFiP']
      end

      it 'explains that the reported delay is the one given by the business leader' do
        expect(page).to have_css('p.fr-icon-information-line', text: 'Le délai est celui indiqué par la personne.')
      end
    end

    context 'with a single partner, no disclaimer and no related testimonial' do
      before { get '/temoignages-entreprises/seul' }

      it 'shows the partner as text under its singular label' do
        expect(page).to have_css('th[scope=row]', text: 'Conseillers intervenus')
        expect(page).to have_css('td', text: 'CMA du Val-d’Oise')
        expect(page).to have_no_css('td li')
      end

      it 'opens the form from the testimonial landing' do
        expect(page).to have_link('Être rappelé pour mon besoin',
                                           href: '/aide-entreprise/contactez-nous/demande/agrement-esus?mtm_campaign=temoignages_entreprises&mtm_kwd=seul')
      end

      it 'has no delay note without a reported delay' do
        expect(page).to have_no_css('p.fr-icon-information-line')
      end

      it 'invites to file a single request in the call to action' do
        expect(page).to have_css('.fr-callout__text', exact_text: 'Vous pouvez déposer une seule demande sur le Service Public Conseillers entreprises. Les partenaires publics et parapublics compétents vous rappellent et se coordonnent pour vous apporter une réponse adaptée à votre situation.')
      end

      it 'links to all the testimonials instead of related ones' do
        expect(page).to have_css('h2', exact_text: 'Autres témoignages')
        expect(page).to have_css('li > a[href="/temoignages-entreprises"]:not([class])', exact_text: 'Voir tous les témoignages d’entreprises')
      end
    end
  end
end
