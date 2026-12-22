module NafCode
  # https://www.insee.fr/fr/information/2028155
  #
  extend ActiveSupport::Concern

  NAF_DATA = YAML.load_file(Rails.root.join('config', 'data', 'naf_codes.yml')).freeze
  NAF2025_DATA = YAML.load_file(Rails.root.join('config', 'data', 'naf2025_codes.yml')).freeze
  NAF_REV2_TO_NAF2025 = YAML.load_file(Rails.root.join('config', 'data', 'naf_rev2_to_naf2025.yml'))['naf_rev2_to_naf2025'].freeze
  NAFA_LIBELLES = YAML.load_file(Rails.root.join('config', 'data', 'nafa_codes.yml'))['nafa_code_to_libelle'].freeze

  def self.naf_libelle(naf_code, level = 'a10')
    return I18n.t('no_data') if naf_code.blank?
    NAF_DATA["naf_libelle_#{level}"].fetch(naf_code, code_not_found)
  end

  def self.level2_libelle(naf_code)
    return I18n.t('no_data') if naf_code.blank?
    nomenclature_data(naf_code)['naf_libelle_level2'].fetch(level2_code(naf_code), code_not_found)
  end

  def self.naf2025?(naf_code)
    return false if naf_code.blank?
    NAF2025_DATA['naf_libelle_level5'].key?(naf_code.delete('.'))
  end

  def self.nomenclature_data(naf_code)
    naf2025?(naf_code) ? NAF2025_DATA : NAF_DATA
  end

  # Closed facilities and old data still have NAF rév. 2 codes
  def self.naf2025_codes(naf_code)
    return [] if naf_code.blank?
    code = naf_code.delete('.')
    naf2025?(code) ? [code] : NAF_REV2_TO_NAF2025.fetch(code, [])
  end

  def self.code_a10(naf_code)
    return if naf_code.blank?
    nomenclature_data(naf_code)['naf_level2_to_naf_a10'].fetch(level2_code(naf_code), code_not_found)
  end

  def self.level2_code(naf_code)
    return if naf_code.blank?
    naf_code[0..1]
  end

  def self.nafa_libelle(nafa_code)
    return nil if nafa_code.blank?
    nafa_code = nafa_code.gsub(/[^A-Za-z0-9]/, '')
    NAFA_LIBELLES.fetch(nafa_code, code_not_found)
  end

  def self.a10_libelles
    NAF_DATA['naf_libelle_a10']
  end

  def self.code_not_found
    I18n.t('naf_libelle.code_not_found')
  end
end
