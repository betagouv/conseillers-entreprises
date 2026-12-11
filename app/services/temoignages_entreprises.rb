module TemoignagesEntreprises
  COLORS = {
    'cession-reprise' => 'brown-caramel',
    'contactez-nous' => 'blue-cumulus',
    'developpement-commercial' => 'yellow-tournesol',
    'droit-du-travail' => 'purple-glycine',
    'environnement-transition-ecologique' => 'green-bourgeon',
    'financement-projets' => 'blue-ecume',
    'internet-web' => 'orange-terre-battue',
    'recrutement-formation' => 'pink-macaron',
    'sante-securite-travail' => 'pink-tuile'
  }.freeze

  Temoignage = Data.define(:title, :theme_label, :site_theme, :landing, :landing_subject, :publication_date,
                           :presentation, :quote, :author, :essentials, :cta_title,
                           :related_title) do
    def need
      essentials[:need]
    end

    def reported_delay?
      essentials.key?(:reported_delay)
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
