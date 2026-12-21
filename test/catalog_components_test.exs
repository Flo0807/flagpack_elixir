defmodule Flagpack.CatalogComponentsTest do
  use ExUnit.Case, async: true

  import Phoenix.LiveViewTest
  import Phoenix.Component, only: [sigil_H: 2]

  doctest Flagpack

  test "every catalog entry resolves to the same artwork as its legacy component" do
    assert Enum.sort(Enum.map(Flagpack.all(), & &1.asset)) ==
             "assets/flags/*.svg" |> Path.wildcard() |> Enum.map(&Path.basename(&1, ".svg")) |> Enum.sort()

    for entry <- Flagpack.all() do
      assert {:ok, ^entry} = Flagpack.fetch(entry.component)
      assert Flagpack.available?(entry.asset)
      assert Flagpack.to_alpha2(entry.component) == entry.alpha2
      assert Flagpack.to_alpha3(entry.component) == entry.alpha3

      if entry.alpha3 && entry.alpha3 != "AND" do
        legacy = entry.alpha3 |> String.downcase() |> String.to_existing_atom()

        assert render_component(Function.capture(Flagpack, entry.component, 1), id: "sample") ==
                 render_component(Function.capture(Flagpack, legacy, 1), id: "sample")
      end
    end
  end

  test "reserved words work as HEEx components" do
    html = render_component(&reserved/1, %{})
    assert length(LazyHTML.query(LazyHTML.from_fragment(html), "svg") |> Enum.to_list()) == 3
  end

  defp reserved(assigns) do
    ~H"""
    <Flagpack.in /><Flagpack.do /><Flagpack.ad />
    """
  end
end
