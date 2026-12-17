class TranslateMatchFiltersNafCodesToNaf2025 < ActiveRecord::Migration[8.1]
  # N'existe ni en NAF rév. 2 ni en NAF 2025
  CODES_TO_REMOVE = %w[0148Z]

  def up
    MatchFilter.find_each do |match_filter|
      %w[accepted_naf_codes excluded_naf_codes].each do |column|
        naf_codes = match_filter[column]
        next if naf_codes.blank?

        # Une liste vide veut dire aucun filtre : on garde les codes pour ne pas élargir le filtre
        kept_codes = (naf_codes - CODES_TO_REMOVE).presence || naf_codes
        translated_codes = kept_codes.flat_map { |naf_code| NafCode.naf2025_codes(naf_code).presence || [naf_code] }.uniq

        invalid_codes = translated_codes.reject { |naf_code| NafCode.naf2025?(naf_code) }
        puts "MatchFilter #{match_filter.id} (#{column}) : #{invalid_codes.join(', ')} à corriger à la main" if invalid_codes.any?

        match_filter.update_columns(column => translated_codes)
      end
    end
  end

  # Plusieurs codes NAF rév. 2 partagent les mêmes successeurs
  def down
    raise ActiveRecord::IrreversibleMigration
  end
end
