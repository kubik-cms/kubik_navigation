# frozen_string_literal: true

module Kubik
  module Navigable
    module LinkReference
      module_function

      def parse(ref)
        case ref
        when Hash
          ref.with_indifferent_access
        when String
          return {}.with_indifferent_access if ref.blank?

          JSON.parse(ref).with_indifferent_access
        else
          {}.with_indifferent_access
        end
      rescue JSON::ParserError
        {}.with_indifferent_access
      end

      def live_href(ref, resolver: default_resolver)
        resolver.call(parse(ref))
      end

      # Prefer live resolution; fall back to stored + classify stale/broken.
      def resolve_href(ref, resolver: default_resolver)
        data = parse(ref)
        return { url: nil, stale: false, broken: true } if data.blank?

        live = live_href(data, resolver: resolver)
        snapshot = data[:resolved_href].to_s.strip.presence
        url = live.presence || snapshot
        if data[:kind].to_s == "url" && url.blank?
          raw = data[:href].to_s.strip.presence
          url = if defined?(Kubik::Navigable::HrefSanitizer)
                  Kubik::Navigable::HrefSanitizer.sanitize(raw)
                else
                  raw
                end
        end

        stale = live.blank? && snapshot.present?
        broken = live.blank? && url.blank?

        {
          url: url,
          stale: stale,
          broken: broken,
          live: live.presence,
        }
      end

      # Refresh resolved_href when live resolve succeeds; keep prior snapshot on failure.
      def snapshot!(ref, resolver: default_resolver)
        data = parse(ref).dup
        live = live_href(data, resolver: resolver)
        if live.present?
          data[:resolved_href] = live
          data[:resolved_at] = Time.current.iso8601
        elsif data[:kind].to_s == "url"
          href = Kubik::Navigable::HrefSanitizer.sanitize(data[:href]) if defined?(Kubik::Navigable::HrefSanitizer)
          href ||= data[:href].to_s.strip.presence
          if href.present?
            data[:href] = href
            data[:resolved_href] = href
            data[:resolved_at] = Time.current.iso8601
          end
        end
        data
      end

      def deep_snapshot_nav_links!(object, resolver: default_resolver)
        case object
        when Hash
          object.each do |key, value|
            if nav_link_key?(key) && value.present?
              object[key] = snapshot!(value, resolver: resolver)
            else
              deep_snapshot_nav_links!(value, resolver: resolver)
            end
          end
        when Array
          object.each { |entry| deep_snapshot_nav_links!(entry, resolver: resolver) }
        end
        object
      end

      def nav_link_key?(key)
        key.to_s == "nav_link"
      end

      def default_resolver
        return ->(_ref) { nil } unless defined?(Kubik::NavigableLinkHelper)

        helper = Object.new.extend(Kubik::NavigableLinkHelper)
        ->(ref) { helper.kubik_navigable_href(ref) }
      end
    end
  end
end
