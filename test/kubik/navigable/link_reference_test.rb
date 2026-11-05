# frozen_string_literal: true

require "test_helper"
require "kubik/navigable/link_reference"

class KubikNavigableLinkReferenceTest < ActiveSupport::TestCase
  test "snapshot! stores live href and timestamp" do
    ref = snapshot!(
      { "kind" => "url", "href" => "https://example.com" },
      resolver: ->(_ref) { nil },
    )

    assert_equal "https://example.com", ref[:resolved_href]
    assert ref[:resolved_at].present?
  end

  test "snapshot! refreshes resolved_href when live resolve succeeds" do
    ref = snapshot!(
      { "kind" => "item", "navigation_item_id" => 1, "resolved_href" => "/old" },
      resolver: ->(_ref) { "/new" },
    )

    assert_equal "/new", ref[:resolved_href]
  end

  test "snapshot! keeps old resolved_href when live resolve fails" do
    ref = snapshot!(
      { "kind" => "item", "navigation_item_id" => 1, "resolved_href" => "/old" },
      resolver: ->(_ref) { nil },
    )

    assert_equal "/old", ref[:resolved_href]
  end

  test "resolve_href prefers live over snapshot" do
    result = Kubik::Navigable::LinkReference.resolve_href(
      { "kind" => "item", "resolved_href" => "/old" },
      resolver: ->(_ref) { "/live" },
    )

    assert_equal "/live", result[:url]
    assert_not result[:stale]
    assert_not result[:broken]
  end

  test "resolve_href falls back to snapshot when live fails" do
    result = Kubik::Navigable::LinkReference.resolve_href(
      { "kind" => "item", "resolved_href" => "/old" },
      resolver: ->(_ref) { nil },
    )

    assert_equal "/old", result[:url]
    assert result[:stale]
    assert_not result[:broken]
  end

  test "resolve_href marks broken when no live or snapshot" do
    result = Kubik::Navigable::LinkReference.resolve_href(
      { "kind" => "item" },
      resolver: ->(_ref) { nil },
    )

    assert_nil result[:url]
    assert result[:broken]
  end

  private

  def snapshot!(ref, resolver:)
    Kubik::Navigable::LinkReference.snapshot!(ref, resolver: resolver)
  end
end
