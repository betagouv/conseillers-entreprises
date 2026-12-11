source 'https://gem.coop'

ruby '4.0.10'

gem 'rails', '~> 8.0'

gem "json", "< 3" # Remove this line when rails > 8.1.3.1. See https://github.com/rails/rails/issues/58685#issuecomment-5572420067

# Server
gem 'foreman'
gem 'pg'
gem 'puma'
gem 'openssl'

# Assets
gem 'haml-rails'
gem 'dartsass-sprockets'
gem 'terser'
gem 'premailer-rails'
gem 'css_parser'
gem 'jsbundling-rails'

# Parallel processes
gem 'clockwork'
gem 'daemons'
gem 'sidekiq'
gem 'sidekiq-failures'

# Improving models
gem 'devise'
gem 'devise-async'
gem 'devise_invitable', '~> 2.0' # See https://github.com/betagouv/conseillers-entreprises/issues/4843
gem 'user_impersonate2', require: 'user_impersonate'
gem 'pundit'
gem 'auto_strip_attributes'
gem 'acts_as_list'
gem 'aasm'
gem 'active_model_serializers'
gem 'rswag-api'
gem 'rswag-ui'
gem 'ostruct' # for rswag in ruby 4, until https://github.com/rswag/rswag/pull/790 or https://github.com/rswag/rswag/pull/872 is merged and released
gem 'faker'
gem 'pg_search'

# Charts
gem 'highcharts-rails'

# Misc
gem 'activeadmin'
gem 'activeadmin-ajax_filter'
gem 'activeadmin_blaze_theme'
gem 'activeadmin_quill_editor', '~> 1.3.0'
gem 'activeadmin_reorderable'
gem 'http'
gem 'jbuilder'
gem 'turbo-rails'
gem 'rails-i18n'
gem 'honeypot_guard'
gem 'kaminari'
gem 'bootsnap', require: false
gem 'rails_autolink'
gem 'recipient_interceptor'
gem 'ip_anonymizer'
gem 'highline'
gem 'caxlsx'
gem 'caxlsx_rails'
gem 'matrix'
gem 'mjml-rails'
gem 'progress_bar'
gem 'decoupage_administratif'
gem 'parallel'
gem 'omniauth-proconnect'
gem 'omniauth-rails_csrf_protection'
gem 'hashdiff'
gem 'brevo'
gem 'brevo-rails'

# Notifiers
gem 'appsignal'

# Helper gems
gem 'browser'
gem 'metamagic'
gem 'wannabe_bool'
gem 'active_link_to'

# Security
gem 'rack-attack'

# Storage
gem 'aws-sdk-s3', require: false

# Performance
gem 'rorvswild'
gem 'rack-timeout'

group :test do
  gem "capybara", github: "teamcapybara/capybara", ref: "0a1a87bbcee0b1380e3aa547cabc062e35946fdb" # until a new version is released fixing https://github.com/teamcapybara/capybara/issues/2865 is fixed
  gem 'rails-controller-testing'
  gem 'selenium-webdriver'
  gem 'shoulda-matchers'
  gem 'webmock'
  gem 'axe-core-rspec', require: false
  gem 'axe-core-capybara', require: false
  gem 'simplecov', require: false
  gem 'rspec-retry'
  gem 'rspec-sidekiq'
end

group :development, :test do
  gem 'byebug', platform: :mri # Call 'byebug' anywhere in the code to stop execution and get a debugger console
  gem 'factory_bot_rails'
  gem 'rspec-rails'
  gem 'rspec_junit_formatter', require: false
  gem 'parallel_tests'
  gem 'spring-commands-parallel-tests'
  gem 'dotenv-rails'
  gem 'w3c_validators', require: false
  gem 'rswag-specs'
end

group :development do
  gem 'awesome_print'
  gem 'haml_lint', require: false
  gem 'i18n-tasks'
  gem 'listen'
  gem 'web-console'
  gem 'annotaterb'
  gem 'letter_opener_web'
  gem 'bullet'
  gem 'squasher'
  gem 'pp_sql'
  gem 'localhost' # use https in development

  gem 'spring'
  gem 'spring-commands-rspec'

  gem 'rubocop', require: false
  gem 'rubocop-rspec', require: false
  gem 'rubocop-performance', require: false
  gem 'rubocop-rails', require: false
  gem 'rubocop-faker', require: false
  gem 'rubocop-i18n', require: false
  gem 'rubocop-capybara', require: false
  gem 'rubocop-factory_bot', require: false
  gem 'rubocop-rspec_rails', require: false
  gem 'brakeman', require: false
  gem 'rails-erd'
  gem 'ruby-graphviz' # for rails-erd to generate pdf
  gem 'database_consistency', require: false
  gem 'haml_to_erb', require: false
end

# Use Redis for Action Cable
gem 'redis'
gem 'hiredis'
