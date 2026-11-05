module Kubik
  module Navigation
    MAIN_NAVIGATION_MENU_NAME = "Main navigation"

    def self.[](name)
      NavigationFacade.new(name)
    end

    # Host apps override (e.g. legacy Slickr nav_menus hashes for header/footer components).
    def self.all_nav_menus
      {}
    end

    def self.cached_main_menu_children
      Rails.cache.fetch("kubik/navigation/main/#{Kubik::NavigationItem.cache_version}") do
        self[MAIN_NAVIGATION_MENU_NAME]&.children || []
      end
    end

    class Engine < Rails::Engine
      isolate_namespace Kubik
      initializer "kubik_navigation.routes" do
        KubikNavigation::Navigation::Routes.install!
      end
    end
  end
end
