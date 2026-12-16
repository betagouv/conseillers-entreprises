module Admin
  module Patches
    ## !! Monkey-patch overrides !!
    module StringInput
      # Ransack changed its behaviour at version 6.0: the filters are now case-sensitive by default.
      # Before, `:cont` used to create an SQL `ILIKE` statement, now it’s a `LIKE`.,
      # (See https://activerecord-hackery.github.io/ransack/getting-started/search-matches/#case-sensitivity)
      #
      # ActiveAdmin is in the process of changing the default StringInput filters to `i_cont` and friends.
      # (See https://github.com/activeadmin/activeadmin/pull/9134)
      #
      # This is equivalent to adding the filters option manually to each string filter, e.g.
      # `filter :full_name, filters: [:i_cont, :eq, :i_start, :i_end]`
      DEFAULT_STRING_FILTERS = { filters: [:i_cont, :eq, :i_start, :i_end] }

      def options
        DEFAULT_STRING_FILTERS.merge(super)
      end
    end

    ActiveAdmin::Inputs::Filters::StringInput.include StringInput
  end
end
