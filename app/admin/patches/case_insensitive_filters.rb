module Admin
  module Patches
    ## !! Monkey-patch overrides !!

    # Ransack changed its behaviour at version 6.0: the filters are now case-sensitive by default.
    # Before, `:cont` used to create an SQL `ILIKE` statement, now it’s a `LIKE`.,
    # (See https://activerecord-hackery.github.io/ransack/getting-started/search-matches/#case-sensitivity)
    module CaseInsensitiveFilters
      module StringInput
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

      module AjaxCore
        # This is equivalent to specifying the :ransack option to each :ajax_select, e.g.
        # `filter :antenne, as: :ajax_select, data: { url: :admin_antennes_path, search_fields: [:name], ransack: :name_i_cont }`
        def ransack
          ajax_data[:ransack] || "#{ransackify(search_fields).join('_or_')}_i_cont"
        end
      end

      ActiveAdmin::Inputs::AjaxCore.prepend AjaxCore
    end
  end
end
