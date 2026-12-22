module ApiConsumption::Models
  class Company::ApiRechercheEntreprises < Company::Base
    def self.fields
      [
        :activite_principale,
        :activite_principale_naf25,
        :categorie_entreprise,
        :date_creation,
        :date_mise_a_jour,
        :economie_sociale_solidaire,
        :etat_administratif,
        :is_entrepreneur_individuel,
        :nature_juridique,
        :nom_complet,
        :nom_raison_sociale,
        :nombre_etablissements,
        :nombre_etablissements_ouverts,
        :section_activite_principale,
        :siren,
        :tranche_effectif_salarie,
        :errors
      ]
    end

    def name
      company_name = nom_complet.presence || nom_raison_sociale.presence
      (company_name.presence&.titleize)
    end

    def naf_libelle
      @naf_libelle ||= NafCode.level2_libelle(activite_principale_naf25.presence || activite_principale)
    end
  end
end
