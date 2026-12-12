require_relative "boot"
require "rails"
require "active_model/railtie"
require "active_record/railtie"
require "action_controller/railtie"
require "action_view/railtie"
require "rails/test_unit/railtie"
Bundler.require(*Rails.groups)

module BrisPortfolio
  class Application < Rails::Application
    config.load_defaults 8.0
    config.filter_parameters += %i[password email origin destination_a destination_b key token]
    config.session_store :cookie_store, key: "_#{Rails.root.basename}_session",
      same_site: :lax, secure: Rails.env.production?, expire_after: 28_800
    config.action_dispatch.show_exceptions = :rescuable
  end
end
