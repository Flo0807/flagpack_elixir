# Flagpack

[![CI](https://github.com/Flo0807/flagpack_elixir/actions/workflows/ci.yml/badge.svg)](https://github.com/Flo0807/flagpack_elixir/actions/workflows/ci.yml)
[![Hex](https://img.shields.io/hexpm/v/flagpack.svg)](https://hex.pm/packages/flagpack)
[![Hex Docs](https://img.shields.io/badge/hex-docs-green)](https://hexdocs.pm/flagpack/Flagpack.html)

Flagpack provides 4x3 country flags as `Phoenix.Component`. Based on [flagpack.xyz](https://flagpack.xyz/).

The generation of the flags is inspired by [heroicons_elixir](https://github.com/mveytsman/heroicons_elixir).

## Installation

The package can be installed by adding `flagpack` to your list of dependencies in `mix.exs`:

```elixir
def deps do
  [
    {:flagpack, "~> 0.6.1"}
  ]
end
```

## Usage

Each component accepts an optional class attribute in order to be able to add extra classes to the component.

```eex
<Flagpack.usa />
<Flagpack.usa id="my-flag" />
<Flagpack.usa class="size-5" />
```

Pass a string, atom or numeric ISO code directly to `Flagpack.flag/1`.
Only known flags are dispatched. Unknown values raise `ArgumentError`.
Use `Flagpack.available?/1` to check optional input before rendering.

```eex
<Flagpack.flag name={@country_code} />
<Flagpack.flag name={:usa} />
<Flagpack.flag name={:usa} id="my-flag" />
<Flagpack.flag name={:usa} class="size-5" />
```

For additional information and list of all flags see [the docs](https://hexdocs.pm/flagpack/Flagpack.html).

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
