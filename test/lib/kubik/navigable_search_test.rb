# frozen_string_literal: true

require "test_helper"

class Kubik::NavigableSearchTest < ActiveSupport::TestCase
  test "filter options include all navigable types and navigation" do
    options = Kubik::NavigableSearch.filter_options
    keys = options.map { |o| o[:key] }
    assert_includes keys, "all"
    assert_includes keys, "navigation"
    assert_includes keys, "Page"
  end

  test "search is case insensitive on page title" do
    page = pages(:contact)
    result = Kubik::NavigableSearch.search(q: "CONTACT", filter: "Page", scope: :published)
    labels = result[:groups].flat_map { |g| g[:results].map { |r| r[:label] } }
    assert_includes labels, page.title
  end

  test "recent mode returns limited groups when query blank" do
    result = Kubik::NavigableSearch.search(q: "", recent: true, scope: :published)
    assert result[:groups].present?
    result[:groups].each do |group|
      assert group[:results].size <= Kubik::NavigableSearch::RECENT_PER_GROUP
    end
  end

  test "blank query without recent returns no groups" do
    result = Kubik::NavigableSearch.search(q: "", recent: false, scope: :published)
    assert_equal [], result[:groups]
  end
end
