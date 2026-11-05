# frozen_string_literal: true

module Kubik
  module Navigable
    module HrefSanitizer
      ALLOWED_PROTOCOLS = %w[http https mailto].freeze
      module_function

      def sanitize(href)
        raw = href.to_s.strip
        return nil if raw.blank?

        raw = raw.gsub(/[\u0000-\u001F\u007F]/, "")

        if raw.match?(%r{\A[a-z][a-z0-9+\-.]*:}i) && !allowed_absolute?(raw)
          return nil
        end

        raw
      end

      def allowed_absolute?(href)
        uri = URI.parse(href)
        return true if uri.scheme.nil? && uri.host.nil?

        ALLOWED_PROTOCOLS.include?(uri.scheme.to_s.downcase)
      rescue URI::InvalidURIError
        false
      end
    end
  end
end
