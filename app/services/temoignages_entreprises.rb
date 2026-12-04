module TemoignagesEntreprises
  COLORS = {
    'cession-reprise' => 'blue-cumulus',
    'contactez-nous' => 'blue-cumulus',
    'developpement-commercial' => 'yellow-tournesol',
    'droit-du-travail' => 'purple-glycine',
    'entreprise-en-difficulte' => 'blue-ecume',
    'environnement-transition-ecologique' => 'green-bourgeon',
    'financement-projets' => 'blue-ecume',
    'internet-web' => 'orange-terre-battue',
    'recrutement-formation' => 'purple-glycine',
    'sante-securite-travail' => 'purple-glycine'
  }.freeze

  Temoignage = Data.define(:title, :theme_label, :site_theme, :landing, :landing_subject, :publication_date,
                           :presentation, :quote, :author, :essentials, :note, :cta_title, :cta_text,
                           :related_title) do
    def need
      essentials.find { it[:label] == 'Besoin' }&.dig(:text)
    end

    def color
      COLORS.fetch(site_theme)
    end
  end

  def self.data
    @data ||= load.deep_symbolize_keys.transform_values { Temoignage.new(**it) }
  end

  def self.related(key)
    site_theme = data.fetch(key).site_theme
    data.select { |other_key, temoignage| other_key != key && temoignage.site_theme == site_theme }
  end

  def self.site_themes
    data.values.map(&:site_theme).tally.sort_by.with_index { |(_site_theme, count), position| [-count, position] }.to_h
  end

  def self.load
    YAML.load_file(Rails.root.join('config', 'data', 'temoignages_entreprises.yml'), permitted_classes: [Date])
  end
end
