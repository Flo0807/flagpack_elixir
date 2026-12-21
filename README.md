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
    {:flagpack, "~> 0.6.0"}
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

You may use the `Flagpack.flag/1` function and pass a flag name. This can be useful when you want to generate the flag name dynamically.

```eex
<Flagpack.flag name={:usa} />
<Flagpack.flag name={:usa} id="my-flag" />
<Flagpack.flag name={:usa} class="size-5" />
```

For additional information and list of all flags see [the docs](https://hexdocs.pm/flagpack/Flagpack.html).

## Naming

The name of a function for a flag is the country's three letter code (ISO 3166-1 alpha-3) in lowercase. You may search for flags here https://flagpack.xyz/docs/flag-index/.

For Andorra we use the country's two letter code (ISO 3166-1 alpha-2) `ad`, because we are not able to name the function `and`.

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
