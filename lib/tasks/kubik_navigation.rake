# frozen_string_literal: true

namespace :kubik_navigation do
  desc "Recompute stored uri for every navigation menu tree"
  task rebuild_uris: :environment do
    count = Kubik::NavigationItem.rebuild_uri_tree!
    puts "Rebuilt URI trees for #{count} root menu(s)."
  end
end