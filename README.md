# Flagpack

[![CI](https://github.com/Flo0807/flagpack_elixir/actions/workflows/ci.yml/badge.svg)](https://github.com/Flo0807/flagpack_elixir/actions/workflows/ci.yml)
[![Hex](https://img.shields.io/hexpm/v/flagpack.svg)](https://hex.pm/packages/flagpack)
[![Hex Docs](https://img.shields.io/badge/hex-docs-green)](https://hexdocs.pm/flagpack/Flagpack.html)

<p align="center">
  <a href="https://flagpack.dev/">
    <img src="https://flagpack.dev/world.svg" alt="Explore the Flagpack gallery — Elixir and country flags on a globe" width="420">
  </a>
</p>

Flagpack provides 4x3 country flags as `Phoenix.Component`. Based on [flagpack.xyz](https://flagpack.xyz/).

The generation of the flags is inspired by [heroicons_elixir](https://github.com/mveytsman/heroicons_elixir).

[Flag gallery](https://flagpack.dev/) · [Playground](https://flagpack.dev/playground/) · [Documentation](https://flagpack.dev/docs/) · [Code reference](https://flagpack.dev/reference/)

## Installation

The package can be installed by adding `flagpack` to your list of dependencies in `mix.exs`:

```elixir
def deps do
  [
    {:flagpack, "~> 0.8.0"}
  ]
end
```

## Usage

Use an alpha-2 component for a fixed flag or pass a code from your data
directly to `Flagpack.flag/1`. No atom conversion is needed.

```heex
<Flagpack.de />
<Flagpack.usa id="my-flag" class="size-5" />
<Flagpack.flag code="DE" />
<Flagpack.flag code="deu" />
<Flagpack.flag code="276" />
<Flagpack.flag code={@country_code} fallback={:globe} />
<Flagpack.flag code={@optional_code} fallback={:empty} />
<Flagpack.flag name={:usa} />
```

Pass either `code` or the original `name` attribute. Both accept the same
identifiers. The default `fallback={:raise}` raises `ArgumentError` on
missing or unknown flags. Choose `:globe` for a neutral globe or `:empty`
to render nothing. Set a stable, unique `id` for each instance in lists.

For additional information and list of all flags see [the docs](https://hexdocs.pm/flagpack/Flagpack.html).

## Styling and accessibility

Flags are decorative by default. When the flag conveys information, provide
a localized `label` or `title`. A title creates an SVG `<title>` with a
unique ID. A label takes precedence as the accessible name. Use `decorative`
when adjacent text already conveys the same information.

```heex
<Flagpack.de size={24} rounded border shadow label="Germany" />
<Flagpack.eu title="European Union" shape={:circle} size={:md} />
<Flagpack.flag code={@country_code} shape={:square} wrapper={false} data-testid="flag" />
<Flagpack.us decorative /> United States
```

- `size` is the width in pixels or a preset (`:sm` 1.5rem, `:md` 2rem, `:lg` 3rem).
  Omit it to control the size with CSS.
- `shape` defaults to `:rect` (4:3). Squares and circles crop the edges of
  the artwork. All styles work without a CSS framework.
- The outer `div` receives `id`, `class` and global attributes such as `data-*`
  and `phx-*`. Set `wrapper={false}` to place them directly on the SVG.
  ARIA attributes and `role` always target the SVG.

## Naming

Use lower-case ISO alpha-2 components such as `<Flagpack.de />` or
`<Flagpack.us />`. Existing alpha-3 names such as `<Flagpack.deu />` and
`<Flagpack.usa />` remain available. Andorra uses `<Flagpack.ad />`.
Regional components replace hyphens with underscores, as in `<Flagpack.gb_sct />`.

## Flag metadata

```elixir
{:ok, country} = Flagpack.fetch("DE")
{country.name, country.component, country.alpha3, country.numeric}
# {"Germany", :de, "DEU", "276"}

Flagpack.all()              # All renderable flags, including regional and special entries
Flagpack.codes(:alpha2)     # ISO codes only. Also accepts :alpha3 and :numeric
Flagpack.available?("EU")   # true
Flagpack.to_alpha3("DE")    # "DEU"
Flagpack.to_alpha2("DEU")   # "DE"
Flagpack.fetch("ZZ")        # :error
```

Lookups accept strings, atoms and numeric ISO codes. Strings are trimmed and
matched case-insensitively. Code conversions return `nil` for unknown inputs
or entries without the requested ISO code. Use `country.component` for a
renderable function name and `country.asset` for the artwork identifier.

## Coverage

The collection includes 248 ISO 3166-1 entries, the EU and rainbow flags,
and regional flags. For the Caribbean Netherlands, choose the relevant
island explicitly. The aggregate codes `BQ`, `BES` and `535` do not select
one island on behalf of the others.

```heex
<Flagpack.eu />
<Flagpack.rainbow />
<Flagpack.bq_bo /> <%!-- Bonaire --%>
<Flagpack.bq_sa /> <%!-- Saba --%>
<Flagpack.bq_se /> <%!-- Sint Eustatius --%>
```

See the [asset notes](https://github.com/Flo0807/flagpack_elixir/blob/main/assets/README.md)
for the source revision and import instructions.

## Contributing

Edit the SVGs in `assets/flags` or the template in `assets/flagpack.eex`.
Run `mix build` with the project's pinned development dependencies and commit
the updated `lib/flagpack.ex`. Use `mix build --check` to detect stale output
without modifying files. Run `mix test` to exercise the generated components.
