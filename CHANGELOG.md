# Changelog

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
  rendering APIs. The `mix build` generator is now available only in the
  source checkout. [#265](https://github.com/Flo0807/flagpack_elixir/pull/265)

[Full changelog](https://github.com/Flo0807/flagpack_elixir/compare/0.6.0...0.6.1)
