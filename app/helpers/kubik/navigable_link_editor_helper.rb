# frozen_string_literal: true

module Kubik
  module NavigableLinkEditorHelper
    def kubik_navigable_filter_options_json
      Kubik::NavigableSearch.filter_options.to_json
    end

    def kubik_navigable_search_url
      search_navigable_admin_kubik_navigation_items_path(format: :json)
    end

    def kubik_navigable_link_summary(ref)
      data = Kubik::Navigable::LinkReference.parse(ref)
      return "No link" if data.blank?

      if data[:kind].to_s == "url"
        href = Kubik::Navigable::HrefSanitizer.sanitize(data[:href]) || data[:href].to_s
        return "URL · #{href.presence || '—'}"
      end

      resolved = Kubik::Navigable::LinkReference.resolve_href(data)
      href = resolved[:url].to_s.presence || "—"

      if data[:kind].to_s == "item" && data[:navigation_item_id].present?
        item = Kubik::NavigationItem.find_by(id: data[:navigation_item_id])
        label = item ? "#{item.root_title}: #{item.title}" : "Navigation item ##{data[:navigation_item_id]}"
        return "System · #{label} → #{href}"
      end

      if data[:resource_type].present? && data[:resource_id].present?
        klass = data[:resource_type].to_s.safe_constantize
        record = klass&.find_by(id: data[:resource_id])
        type_label = Kubik::NavigableResources.instance.find_class(data[:resource_type])&.resource_title ||
                     data[:resource_type]
        record_label = record.try(:title) || "##{data[:resource_id]}"
        return "System · #{type_label} · #{record_label} → #{href}"
      end

      "System · #{href}"
    end

    def kubik_navigable_ui_mode(ref)
      data = Kubik::Navigable::LinkReference.parse(ref)
      data[:kind].to_s == "url" ? "manual" : "system"
    end
  end
end
