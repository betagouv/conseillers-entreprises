require 'rails_helper'

describe SitemapGenerator do
  describe '.perform' do
    subject(:temoignages_entreprises) { described_class.perform.find { it.key?(:temoignages_entreprises) }&.dig(:temoignages_entreprises) }

    it 'lists the company testimonials index' do
      expect(temoignages_entreprises).to include(
        loc: Rails.application.routes.url_helpers.temoignages_entreprises_url,
        title: 'Témoignages d’entreprises'
      )
    end

    it 'lists every company testimonial page with its publication date' do
      key, temoignage = TemoignagesEntreprises.data.first
      elements = temoignages_entreprises[:elements]

      expect(elements.size).to eq TemoignagesEntreprises.data.size
      expect(elements.first.values.first).to include(
        loc: Rails.application.routes.url_helpers.temoignages_entreprise_url(key),
        title: temoignage.title,
        lastmod: temoignage.publication_date.iso8601
      )
    end
  end
end
