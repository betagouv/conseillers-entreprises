require 'rails_helper'

describe TemoignagesEntreprises do
  let(:temoignages) { described_class.data }

  describe '.data' do
    it 'fills every required field' do
      required_fields = %i[
        title theme_label site_theme landing landing_subject publication_date presentation quote
        author essentials cta_title cta_text related_title
      ]

      temoignages.each do |key, temoignage|
        required_fields.each do |field|
          expect(temoignage.public_send(field)).to be_present, "#{key} has no #{field}"
        end
      end
    end

    it 'gives every essential item a label and a value' do
      temoignages.each do |key, temoignage|
        temoignage.essentials.each do |essential|
          expect(essential[:label]).to be_present, "#{key} has an essential item without label"
          expect(essential[:text].presence || essential[:items].presence).to be_present, "#{key}: #{essential[:label]} is empty"
        end
      end
    end
  end

  describe '#color' do
    let(:card_styles) { Rails.root.join('app', 'assets', 'stylesheets', 'pages', 'pages.sass').read }

    it 'gives every testimonial a DSFR illustrative colour styled on its card' do
      temoignages.each do |key, temoignage|
        expect(card_styles).to include(temoignage.color), "#{key} has no card style for #{temoignage.color}"
      end
    end

    it 'gives each subject its own colour, green being kept for the ecological transition' do
      colors = described_class::COLORS

      expect(colors.values).to eq colors.values.uniq
      expect(colors.select { |_site_theme, color| color.start_with?('green') }.keys).to eq ['environnement-transition-ecologique']
    end
  end

  describe '.related' do
    let(:key) { :'credit-impot-formation-dirigeants' }

    it 'returns the other testimonials of the same site theme, without the testimonial itself' do
      related = described_class.related(key)

      expect(related.keys).to include(:'statut-jeune-entreprise-innovante', :'credit-impot-innovation')
      expect(related).not_to have_key(key)
      expect(related.values.map(&:site_theme)).to all(eq temoignages[key].site_theme)
    end
  end

  describe '.site_themes' do
    it 'counts the testimonials of each site theme, most used first' do
      counts = described_class.site_themes.values

      expect(counts.sum).to eq temoignages.size
      expect(counts).to eq counts.sort.reverse
    end

    it 'gives every site theme a subject filter label' do
      described_class.site_themes.each_key do |site_theme|
        expect(I18n.exists?("about.temoignages_entreprises.site_themes.#{site_theme}")).to be(true), "#{site_theme} has no filter label"
      end
    end
  end
end
