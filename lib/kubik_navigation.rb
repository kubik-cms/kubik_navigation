# frozen_string_literal: true

require "acts_as_list"
require "ancestry"
require "kubik/kubik_navigation"

module KubikNavigation
  class Error < StandardError; end

  module Rails
    # Main engine file
    class Engine < ::Rails::Engine
      isolate_namespace KubikNavigation

      config.assets.precompile += %w[kubik_navigation.js]
      initializer :kubik_navigation do
        ActiveAdmin.application.load_paths += Dir["#{File.dirname(__FILE__)}/active_admin"]
        ActiveAdmin.application.load_paths += Dir["#{File.dirname(__FILE__)}/active_admin/views"]
      end
      config.to_prepare do
        ActiveSupport.on_load(:action_controller) do
          helper ::Kubik::NavigableHelper
          helper ::Kubik::NavigableLinkEditorHelper
          include ::Kubik::NavigableController
        end
      end
    end
  end
end
