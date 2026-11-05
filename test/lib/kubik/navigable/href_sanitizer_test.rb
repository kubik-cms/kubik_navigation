# frozen_string_literal: true

require "test_helper"

class Kubik::Navigable::HrefSanitizerTest < ActiveSupport::TestCase
  test "allows relative paths" do
    assert_equal "/contact", Kubik::Navigable::HrefSanitizer.sanitize("/contact")
  end

  test "rejects javascript urls" do
    assert_nil Kubik::Navigable::HrefSanitizer.sanitize("javascript:alert(1)")
  end

  test "allows https urls" do
    assert_equal "https://example.com", Kubik::Navigable::HrefSanitizer.sanitize("https://example.com")
  end
end
