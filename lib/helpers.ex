defmodule Flagpack.Helpers do
  @doc "Returns the English name of a flag, or `nil` for unknown codes."
  def country_name_by_alpha(code) do
    case Flagpack.Catalog.fetch(code) do
      {:ok, entry} -> entry.name
      :error -> nil
    end
  end

  @doc """
  Scopes SVG IDs and local URL references to the component instance.
  Rejects duplicate definitions and references that would point outside the SVG.
  """
  def templatize_ids(svg) do
    definitions = ~r/\sid="([^"]+)"/
    ids = for [_, id] <- Regex.scan(definitions, svg), do: id

    if ids != Enum.uniq(ids), do: raise(ArgumentError, "duplicate SVG IDs")

    scoped = Regex.replace(definitions, svg, fn _, id -> ~s| id={"#{id}_\#{@id}"}| end)

    Regex.replace(~r/([\w-]+)="url\(#([^"]+)\)"/, scoped, fn _, attr, id ->
      unless id in ids, do: raise(ArgumentError, "unresolved SVG reference to #{inspect(id)}")
      ~s|#{attr}={"url(##{id}_\#{@id})"}|
    end)
  end
end
