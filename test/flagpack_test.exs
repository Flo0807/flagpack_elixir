defmodule FlagpackTest do
  use ExUnit.Case, async: true

  import Phoenix.LiveViewTest

  for path <- Path.wildcard("assets/flags/*.svg") do
    code = path |> Path.basename(".svg") |> String.trim() |> String.downcase() |> String.replace("-", "_")
    component = if code == "and", do: :ad, else: String.to_atom(code)

    test "#{component} renders the same SVG directly and by name" do
      component = unquote(component)
      attrs = %{id: "flag", class: "example"}
      html = render_component(Function.capture(Flagpack, component, 1), attrs)
      assert render_component(&Flagpack.flag/1, Map.put(attrs, :name, component)) == html

      doc = LazyHTML.from_fragment(html)
      assert [svg] = LazyHTML.query(doc, "div#flag.example > svg") |> Enum.to_list()
      assert Enum.any?(LazyHTML.query(svg, "path"))
      ids = LazyHTML.attribute(LazyHTML.query(doc, "[id]"), "id")
      assert ids == Enum.uniq(ids)
      assert html =~ ~s|viewBox="0 0 32 24"|

      for [_, target] <- Regex.scan(~r/url\(#([^"]+)\)"/, html) do
        assert target in ids
        assert String.ends_with?(target, "_flag")
      end
    end
  end

  test "two instances get separate IDs and masks" do
    first = render_component(&Flagpack.usa/1, %{})
    second = render_component(&Flagpack.usa/1, %{})
    doc = LazyHTML.from_fragment(first <> second)
    assert [a, b] = LazyHTML.attribute(LazyHTML.query(doc, "div"), "id")
    refute a == b

    for {html, id} <- [{first, a}, {second, b}] do
      assert html =~ ~s|id="USA_svg__a_#{id}"|
      assert html =~ ~s|mask="url(#USA_svg__a_#{id})"|
    end
  end

  test "generated documentation identifies the flag and its component" do
    {:docs_v1, _, _, _, _, _, docs} = Code.fetch_docs(Flagpack)
    assert {{:function, :usa, 1}, _, _, %{"en" => doc}, _} = List.keyfind(docs, {:function, :usa, 1}, 0)
    assert doc =~ "United States"
    assert doc =~ "<Flagpack.usa"
  end
end
