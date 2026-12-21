# Changelog

## 0.8.0 (2026-12-21)

### New features

- Style any flag or the globe fallback with `size`, `shape`, `rounded`,
  `border` and `shadow`. Use a pixel width or the `:sm`, `:md` and `:lg`
  presets. Square and circular shapes crop the artwork from the center.
- Set `wrapper={false}` to render the SVG directly. The default 4:3 layout
  and outer div remain in place. Global attributes such as `data-*` and
  `phx-*` follow the wrapper, while `role` and ARIA attributes always
  apply to the SVG.

### Accessibility

- Unlabelled flags now default to `aria-hidden="true"`. Give informative
  flags a localized `label` or `title`. Use `decorative` when nearby text
  already conveys the same information.
  [#272](https://github.com/Flo0807/flagpack_elixir/pull/272)

[Full changelog](https://github.com/Flo0807/flagpack_elixir/compare/0.7.0...0.8.0)

## 0.7.0 (2026-12-21)

### New features

- Use alpha-2 components such as `<Flagpack.de />` alongside existing alpha-3
  components. Discover flags with `Flagpack.all/0`, look up metadata with
  `Flagpack.fetch/1` and convert codes with `Flagpack.to_alpha2/1` and
  `Flagpack.to_alpha3/1`. [#269](https://github.com/Flo0807/flagpack_elixir/pull/269)
- Pass alpha-2, alpha-3, numeric, regional or special identifiers to
  `Flagpack.flag/1` using either `code` or the existing `name` attribute.
  Choose `fallback={:globe}` or `fallback={:empty}` for missing or unknown
  flags. [#271](https://github.com/Flo0807/flagpack_elixir/pull/271)

### Enhancements

- Add Algeria, Christmas Island, Mayotte, Myanmar, Tokelau, the European
  Union and the rainbow flag, bringing the catalog to 258 flags.
  [#268](https://github.com/Flo0807/flagpack_elixir/pull/268)

### Bug fixes

- Resolve dynamic names through the flag catalog to prevent recursive calls
  and dispatch to unrelated functions. Missing or unknown flags now raise
  `ArgumentError` by default. [#270](https://github.com/Flo0807/flagpack_elixir/pull/270)

[Full changelog](https://github.com/Flo0807/flagpack_elixir/compare/0.6.1...0.7.0)

## 0.6.1 (2026-12-21)

### Bug fixes

- Correct country names, ISO codes and the Monaco asset filename. The name
  helper now recognizes `GB`, `KN` and `MCO` and returns `nil` for blank or
  unknown codes. [#266](https://github.com/Flo0807/flagpack_elixir/pull/266)
- Repair broken SVG mask references in eight flags, scope clip paths to each
  instance, restore Eritrea's 4:3 viewBox and update Syria to the three-star
  design. [#267](https://github.com/Flo0807/flagpack_elixir/pull/267)

### Enhancements

- Check generated components for drift and test all 251 flags through both
  rendering APIs. The component generator is now available only in the
  source checkout. [#265](https://github.com/Flo0807/flagpack_elixir/pull/265)

[Full changelog](https://github.com/Flo0807/flagpack_elixir/compare/0.6.0...0.6.1)

## 0.6.0 (2025-10-03)

- Add an optional `id` to flag components. Each instance gets a unique ID
  when none is provided. Internal SVG IDs use this suffix so repeated flags
  can share a page without collisions. [#173](https://github.com/Flo0807/flagpack_elixir/pull/173)
- Update ExDoc to 0.38.4. [#165](https://github.com/Flo0807/flagpack_elixir/pull/165)

[Release notes](https://github.com/Flo0807/flagpack_elixir/releases/tag/0.6.0)

## 0.5.2 (2025-02-05)

- Test the package against multiple Phoenix LiveView versions. [#93](https://github.com/Flo0807/flagpack_elixir/pull/93)
- Update the ExDoc requirement to `~> 0.37.0`. [#104](https://github.com/Flo0807/flagpack_elixir/pull/104)

[Release notes](https://github.com/Flo0807/flagpack_elixir/releases/tag/0.5.2)

## 0.5.1 (2024-12-29)

- Update the ExDoc requirement to `~> 0.36.0`. [#91](https://github.com/Flo0807/flagpack_elixir/pull/91)

[Release notes](https://github.com/Flo0807/flagpack_elixir/releases/tag/0.5.1)

## 0.5.0 (2024-12-07)

- Correct country names. Thanks to [@kianmeng](https://github.com/kianmeng)
  for the fix in [#59](https://github.com/Flo0807/flagpack_elixir/pull/59).
- Allow Phoenix LiveView 0.18.0 and later. [#85](https://github.com/Flo0807/flagpack_elixir/pull/85)

[Release notes](https://github.com/Flo0807/flagpack_elixir/releases/tag/0.5.0)

## 0.4.1 (2024-02-03)

- Document `Flagpack.flag/1` with examples and clarify the `name` attribute.

[Release notes](https://github.com/Flo0807/flagpack_elixir/releases/tag/0.4.1)

## 0.4.0 (2024-02-03)

- Require Elixir 1.16 or later in the 1.x series.
- Rename the Helpers module to `Flagpack.Helpers`.
- Change the generator template extension from `.exs` to `.eex` to fix a syntax error.

[Release notes](https://github.com/Flo0807/flagpack_elixir/releases/tag/0.4.0)

## 0.3.0 (2023-09-28)

- Update the Phoenix LiveView requirement to `~> 0.20.0`.

[Hex package](https://hex.pm/packages/flagpack/0.3.0)

## 0.2.0 (2023-08-19)

- Update the Phoenix LiveView requirement to `~> 0.19.3` and the ExDoc
  requirement to `~> 0.30.2`.

[Hex package](https://hex.pm/packages/flagpack/0.2.0)

## 0.1.0 (2023-01-05)

- Release 251 inline SVG flags as 4:3 Phoenix components. Render a flag
  directly or by name with `Flagpack.flag/1` and pass optional CSS classes.

[Hex package](https://hex.pm/packages/flagpack/0.1.0)
