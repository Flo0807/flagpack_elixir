defmodule Flagpack.Country do
  @moduledoc """
  Metadata for a renderable Flagpack flag.

  `alpha2`, `alpha3`, and `numeric` are the ISO 3166-1 codes for ISO
  entries. Regional and special flags use `asset` for their identifier and
  leave the ISO fields unset. Use `component` for the preferred HEEx function
  name or `legacy_component` for the original function.
  """

  @enforce_keys [:name, :component, :asset]

  defstruct [
    :name,
    :alpha2,
    :alpha3,
    :numeric,
    :component,
    :asset,
    :legacy_component,
    :kind
  ]

  @type kind :: :iso | :regional | :special

  @type t :: %__MODULE__{
          name: String.t(),
          alpha2: String.t() | nil,
          alpha3: String.t() | nil,
          numeric: String.t() | nil,
          component: atom(),
          asset: String.t(),
          legacy_component: atom() | nil,
          kind: kind()
        }
end
