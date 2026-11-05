# frozen_string_literal: true

module Kubik
  module Navigable
    module LinkAttributeOptions
      TARGET_OPTIONS = [
        ["Same tab", ""],
        ["New tab", "_blank"],
        ["Parent frame", "_parent"],
        ["Top frame", "_top"],
      ].freeze

      REL_OPTIONS = [
        ["None", ""],
        ["noopener noreferrer", "noopener noreferrer"],
        ["noopener", "noopener"],
        ["noreferrer", "noreferrer"],
        ["nofollow", "nofollow"],
        ["sponsored", "sponsored"],
        ["ugc", "ugc"],
      ].freeze

      module_function

      def target_options_for_select(selected = nil)
        options_for(TARGET_OPTIONS, selected)
      end

      def rel_options_for_select(selected = nil)
        options_for(REL_OPTIONS, selected)
      end

      def options_for(pairs, selected)
        pairs.map do |label, value|
          { label: label, value: value, selected: value.to_s == selected.to_s }
        end
      end
    end
  end
end
