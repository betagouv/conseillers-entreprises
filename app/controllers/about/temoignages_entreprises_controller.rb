# frozen_string_literal: true

class About::TemoignagesEntreprisesController < PagesController
  def index
    @all_temoignages = TemoignagesEntreprises.data
    @site_themes = TemoignagesEntreprises.site_themes
    @sujet = params.permit(:sujet)[:sujet].presence_in(@site_themes.keys)
    @temoignages = @sujet ? @all_temoignages.select { |_key, temoignage| temoignage.site_theme == @sujet } : @all_temoignages
  end

  def show
    @key = params[:id]
    @temoignage = TemoignagesEntreprises.data.fetch(@key.to_sym) { not_found }
    @related = TemoignagesEntreprises.related(@key.to_sym)
    @new_solicitation_path = new_solicitation_path(landing_slug: @temoignage.landing, landing_subject_slug: @temoignage.landing_subject,
                                                   mtm_campaign: 'temoignages_entreprises', mtm_kwd: @key)
  end
end
