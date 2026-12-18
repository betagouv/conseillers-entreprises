module SitemapGenerator
  def self.perform
    @content = []

    # Landing pages
    landings = Landing.intern.not_archived.preload(:landing_themes)

    # Pour afficher en premier la landing 'accueil'
    landings.where(slug: 'accueil').find_each do |landing|
      create_landing_hash(landing)
    end
    landings.where.not(slug: 'accueil').find_each do |landing|
      create_landing_hash(landing)
    end

    # Misc static pages
    static_pages = [
      { url: Rails.application.routes.url_helpers.comment_ca_marche_url, title: I18n.t('about.comment_ca_marche.title') },
      { url: Rails.application.routes.url_helpers.public_index_url, title: I18n.t('usage_stats') },
      { url: Rails.application.routes.url_helpers.accessibilite_url, title: I18n.t('about.accessibilite.title') },
      { url: Rails.application.routes.url_helpers.mentions_legales_url, title: I18n.t('about.mentions_legales.title') },
      { url: Rails.application.routes.url_helpers.mentions_d_information_url, title: I18n.t('about.mentions_d_information.title') },
      { url: Rails.application.routes.url_helpers.cgu_url, title: I18n.t('cgu') },
    ]
    static_pages.each_with_index do |page, idx|
      page_elt = {
        loc: page[:url],
        priority: 0.5,
        title: page[:title],
        href: true,
        changefreq: 'monthly',
        level: 1,
        lastmod: 1.month.ago.iso8601
      }
      @content << { "page_#{idx}": page_elt }
    end

    # Témoignages
    temoignages_elt = {
      loc: Rails.application.routes.url_helpers.temoignages_experts_url,
      priority: 0.5,
      title: I18n.t('about.temoignages_experts.title'),
      href: true,
      changefreq: 'monthly',
      level: 1,
      lastmod: 1.month.ago.iso8601,
      elements: []
    }
    TemoignagesExperts.data.each do |key, temoignage|
      temoignage_elt = {
        loc: Rails.application.routes.url_helpers.temoignages_expert_url(key),
        priority: 0.3,
        title: temoignage.title,
        href: true,
        changefreq: 'yearly',
        level: 3,
        lastmod: temoignage.publication_date.iso8601
      }

      temoignages_elt[:elements] << { "temoignage_#{key}": temoignage_elt }
    end

    @content << { temoignages: temoignages_elt }

    # Témoignages d’entreprises
    temoignages_entreprises_elt = {
      loc: Rails.application.routes.url_helpers.temoignages_entreprises_url,
      priority: 0.5,
      title: I18n.t('about.temoignages_entreprises.title'),
      href: true,
      changefreq: 'monthly',
      level: 1,
      lastmod: TemoignagesEntreprises.data.values.map(&:publication_date).max.iso8601,
      elements: []
    }
    TemoignagesEntreprises.data.each do |key, temoignage|
      temoignage_elt = {
        loc: Rails.application.routes.url_helpers.temoignages_entreprise_url(key),
        priority: 0.3,
        title: temoignage.title,
        href: true,
        changefreq: 'yearly',
        level: 3,
        lastmod: temoignage.publication_date.iso8601
      }
      temoignages_entreprises_elt[:elements] << { "temoignage_entreprise_#{key}": temoignage_elt }
    end

    @content << { temoignages_entreprises: temoignages_entreprises_elt }
  end

  def self.create_landing_hash(landing)
    landing_elt = {
      loc: Rails.application.routes.url_helpers.landing_url(landing),
      priority: 0.9,
      lastmod: landing.updated_at.iso8601,
      title: I18n.t(landing.slug, scope: 'sitemap', default: landing.title),
      href: true,
      changefreq: 'weekly',
      level: 1,
      elements: []
    }

    landing.landing_themes.not_archived.preload(:landing_subjects).find_each do |landing_theme|
      landing_theme_elt = {
        loc: Rails.application.routes.url_helpers.landing_theme_url(landing, landing_theme),
        priority: 0.7,
        lastmod: landing_theme.updated_at.iso8601,
        title: landing_theme.title,
        href: true,
        changefreq: 'weekly',
        level: 2,
        elements: []
      }

      landing_theme.landing_subjects.not_archived.each do |landing_subject|
        landing_subject_elt = {
          loc: Rails.application.routes.url_helpers.new_solicitation_url(landing.slug, landing_subject.slug),
          priority: 0.7,
          lastmod: landing_subject.updated_at.iso8601,
          title: landing_subject.title,
          href: true,
          changefreq: 'weekly',
          level: 3
        }
        landing_theme_elt[:elements] << { child_page: landing_subject_elt }
      end
      landing_elt[:elements] << { child_page: landing_theme_elt }
    end
    @content << { "#{landing.slug}": landing_elt }
  end
end
