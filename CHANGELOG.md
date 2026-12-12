## [Unreleased]

### Changed

- Navigable link editor partial: collapsible summary and style metadata.

## [0.1.10] - 2026-12-12

### Added

- `Kubik::NavigationItem#uri_segment_slugs` and transparent root menus: named root tree slugs are omitted from public URIs.
- `Kubik::NavigationItem.rebuild_uri_tree!` and `kubik_navigation:rebuild_uris` to refresh stored `uri` after rule or data fixes.

### Changed

- `computed_uri` uses `uri_segment_slugs` (paths start at first-level children; nested `node` segments unchanged).

### Host apps

- Deploy gem, then run `bin/rails kubik_navigation:rebuild_uris` on each environment.

## [0.1.9] - 2026-11-06

### Added

- `Kubik::NavigableSearch` for grouped navigable picker search (resources + navigation items, recent mode).
- Navigable link value objects: `Kubik::Navigable::LinkReference`, `HrefSanitizer`, `LinkAttributeOptions`.
- Admin navigable link editor partial (`app/views/kubik/shared/_navigable_link_editor.html.erb`) and `Kubik::NavigableLinkEditorHelper`.
- Stimulus `kubik-navigable-link` controller for inline link editing alongside the existing picker.
- Tests for href sanitization, link references, and navigable search.

### Changed

- `Kubik::Navigable`, `KubikNavigableInput`, Active Admin navigations, and navigable link helpers for the unified editor UX.
- Navigable picker TypeScript controller and package dist rebuild.

### Package

- Bump `@kubik-cms/navigation` to **0.1.9**, `npm run build` in `package/`, then `bin/kubik-gems sync --link-js` in host apps.

### Ruby gem

- Bump `kubik_navigation` gemspec patch (currently **0.1.8**); host apps: `bundle update kubik_navigation`.

## [0.1.8] - 2026-11-04

### Changed

- `Kubik::NavigationItem` listing/routable attribute handling and URI validation for admin pickers.
- `Kubik::Navigable` scope API aligned with WYSIWYG navigable link fields.
- Navigable picker Stimulus: registers cleanly alongside `@kubik-cms/wysiwyg` host wiring.
- TypeScript: explicit Stimulus target/value typings so `npm run build` (`tsc --noEmit`) passes.

### Package

- `@kubik-cms/navigation` **0.1.8** — rebuild `package/` after pull.

## [0.1.7] - 2026-10-13

### Added

- `Kubik::NavigationItem.cache_version` / `bust_cache!` for menu cache keys.
- `Kubik::Navigation["…"]` on the engine module (no `class`/`module` name clash).
- Legacy resource resolution from URI slug when `params['id']` is blank; routable items without a resolved record stay visible when `uri` + `controller` are set.

### Changed

- Menu children ordered by `acts_as_list` `position`.
- Navigation facade filters visible children after ordering.

## [0.1.6] - 2026-10-13

### Added

- Dual-read of JSON `params` (no required schema change), listing mounts, `use_kubik_navigation` constraints, navigable pickers, WYSIWYG link helper.

### Changed

- URI matching accepts with or without a leading slash. Optional column upgrade via `rails generate kubik:navigation:upgrade`.

## [0.1.0] - 2021-06-04

- Initial release
