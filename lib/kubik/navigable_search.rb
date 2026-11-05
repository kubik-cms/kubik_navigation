# frozen_string_literal: true

module Kubik
  module NavigableSearch
    NAVIGATION_KEY = "navigation"
    NAVIGATION_LABEL = "Navigation items"
    RECENT_PER_GROUP = 5
    SEARCH_LIMIT_PER_GROUP = 25

    module_function

    def filter_options
      options = [{ key: "all", label: "All" }]
      Kubik::NavigableResources.instance.select_collection.each do |model|
        options << { key: model.class_name, label: model.resource_title }
      end
      options << { key: NAVIGATION_KEY, label: NAVIGATION_LABEL }
      options
    end

    def search(q:, filter: "all", recent: false, scope: :published, href_resolver: default_href_resolver)
      query = q.to_s.strip
      recent_mode = ActiveModel::Type::Boolean.new.cast(recent) && query.blank?
      return { groups: [] } if query.blank? && !recent_mode

      groups = []

      unless filter.to_s == NAVIGATION_KEY
        navigable_groups(query, filter: filter, recent: recent_mode, scope: scope, href_resolver: href_resolver).each do |group|
          groups << group if group[:results].present? || !query.present?
        end
      end

      unless navigable_only_filter?(filter)
        nav_group = navigation_group(query, recent: recent_mode, href_resolver: href_resolver)
        groups << nav_group if nav_group[:results].present? || !query.present?
      end

      if query.present?
        groups.reject! { |g| g[:results].blank? }
      end

      { groups: groups }
    end

    def navigable_only_filter?(filter)
      filter.to_s.present? && filter.to_s != "all" && filter.to_s != NAVIGATION_KEY
    end

    def navigable_groups(query, filter:, recent:, scope:, href_resolver:)
      models = Kubik::NavigableResources.instance.select_collection.to_a
      if navigable_only_filter?(filter)
        models.select! { |m| m.class_name.to_s == filter.to_s }
      end

      models.filter_map do |model_config|
        results = records_for_model(model_config, query, recent: recent, scope: scope, href_resolver: href_resolver)
        {
          key: model_config.class_name,
          label: model_config.resource_title,
          results: results,
        }
      end
    end

    def records_for_model(model_config, query, recent:, scope:, href_resolver:)
      klass = model_config.class_name.safe_constantize
      return [] unless klass

      relation = klass.respond_to?(scope) ? klass.public_send(scope) : klass.all
      relation = apply_recent_order(relation, klass)
      relation = apply_query(relation, klass, model_config, query) if query.present?
      limit = recent ? RECENT_PER_GROUP : SEARCH_LIMIT_PER_GROUP
      relation = relation.limit(limit)

      relation.map do |record|
        ref = {
          kind: "resource",
          resource_type: model_config.class_name,
          resource_id: record.id.to_s,
        }
        href = href_resolver.call(ref)
        subtitle = record.try(:slug).presence || href.to_s
        {
          id: "#{model_config.class_name}:#{record.id}",
          label: record.try(:title) || record.to_s,
          subtitle: subtitle,
          href: href,
          ref: ref,
        }
      end
    end

    def apply_recent_order(relation, klass)
      if klass.column_names.include?("updated_at")
        relation.order(updated_at: :desc)
      elsif klass.column_names.include?("published_at")
        relation.order(published_at: :desc)
      else
        relation.order(id: :desc)
      end
    end

    def apply_query(relation, klass, model_config, query)
      attrs = Array(model_config.search_attributes).presence || [:title]
      pattern = "%#{ActiveRecord::Base.sanitize_sql_like(query.downcase)}%"
      clauses = []
      binds = {}

      attrs.each_with_index do |attr, index|
        next unless klass.column_names.include?(attr.to_s) || klass.instance_methods.include?(attr)

        if klass.column_names.include?(attr.to_s)
          key = :"a#{index}"
          clauses << "LOWER(#{klass.table_name}.#{attr}) LIKE :#{key}"
          binds[key] = pattern
        end
      end

      return relation.none if clauses.empty?

      relation.where(clauses.join(" OR "), binds)
    end

    def navigation_group(query, recent:, href_resolver:)
      relation = Kubik::NavigationItem.routable
      relation = relation.order(updated_at: :desc) if Kubik::NavigationItem.column_names.include?("updated_at")
      if query.present?
        pattern = "%#{ActiveRecord::Base.sanitize_sql_like(query.downcase)}%"
        relation = relation.where(
          "LOWER(kubik_navigation_items.title) LIKE :q OR LOWER(kubik_navigation_items.uri) LIKE :q",
          q: pattern,
        )
      end
      limit = recent ? RECENT_PER_GROUP : SEARCH_LIMIT_PER_GROUP
      results = relation.limit(limit).map do |item|
        ref = { kind: "item", navigation_item_id: item.id.to_s }
        href = href_resolver.call(ref)
        {
          id: "navigation:#{item.id}",
          label: item.title,
          subtitle: "#{item.root_title}: #{item.uri}",
          href: href,
          ref: ref,
        }
      end

      { key: NAVIGATION_KEY, label: NAVIGATION_LABEL, results: results }
    end

    def default_href_resolver
      helper = Object.new.extend(Kubik::NavigableLinkHelper)
      ->(ref) { helper.kubik_navigable_href(ref) }
    end
  end
end
