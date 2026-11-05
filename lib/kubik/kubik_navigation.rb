# frozen_string_literal: true

module KubikNavigation
  # Navigation module
  module Navigation
    require 'kubik/navigation/routes'
    require 'kubik/navigation/engine'
    require 'kubik/navigable_resources'
    require 'kubik/navigable'
    require 'kubik/navigable/link_reference'
    require 'kubik/navigable/link_attribute_options'
    require 'kubik/navigable/href_sanitizer'
    require 'kubik/navigable_search'
    extend ActiveSupport::Concern
  end
end
