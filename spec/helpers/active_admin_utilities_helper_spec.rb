require 'rails_helper'

describe ActiveAdminUtilitiesHelper do
  describe 'naf_a10_collection' do
    subject(:collection) { helper.naf_a10_collection }

    it 'lists the ten A10 sectors as label and code pairs' do
      expect(collection.size).to eq 10
      expect(collection).to include(['Agriculture, sylviculture et pêche', 'AZ'])
    end
  end
end
