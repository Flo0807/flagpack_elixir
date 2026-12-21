defmodule Flagpack.PresentationTest do
  use ExUnit.Case, async: true

  import Phoenix.LiveViewTest
  import Phoenix.Component, only: [sigil_H: 2]

  test "the Germany component renders a labelled, styled SVG" do
    html =
      render_component(&Flagpack.deu/1, %{
        id: "germany",
        label: "Germany",
        title: "German flag",
        size: :sm,
        rounded: true,
        border: true
      })

    assert html =~ ~s(id="germany")
    assert html =~ ~s(role="img")
    assert html =~ ~s(aria-label="Germany")
    assert html =~ "German flag"
    assert html =~ "width: 1.5rem"
    assert html =~ "border-radius: 0.375rem"
    assert html =~ "border: 1px solid"
  end

  test "the dynamic component resolves the DE code" do
    html =
      render_component(&Flagpack.flag/1, %{
        id: "germany-code",
        code: "DE",
        label: "Germany"
      })

    assert html =~ ~s(id="germany-code")
    assert html =~ ~s(aria-label="Germany")
    assert html =~ "DEU_svg__a_germany-code"
  end

  test "unlabelled flags are decorative, and decorative can override a label" do
    for attrs <- [%{}, %{label: "Duplicate", decorative: true}] do
      html = render_component(&Flagpack.de/1, attrs)
      assert html =~ ~s|aria-hidden="true"|
      refute html =~ "aria-label"
      refute html =~ ~s|role="img"|
    end
  end

  test "the title is escaped and scoped to the current flag" do
    html = render_component(&Flagpack.eu/1, id: "europe", title: "<Europe>")
    assert html =~ ~s|aria-labelledby="europe-title"|
    assert html =~ ~s|<title id="europe-title">&lt;Europe&gt;</title>|
    refute html =~ "aria-hidden"
  end

  test "HEEx global attributes reach the appropriate element once" do
    html = render_component(&sample/1, %{})
    doc = LazyHTML.from_fragment(html)
    assert ["example"] == LazyHTML.attribute(LazyHTML.query(doc, "div#de"), "data-test")
    assert ["Germany"] == LazyHTML.attribute(LazyHTML.query(doc, "div#de > svg"), "aria-label")
    assert ["more"] == LazyHTML.attribute(LazyHTML.query(doc, "[aria-describedby]"), "aria-describedby")
    assert ["choose"] == LazyHTML.attribute(LazyHTML.query(doc, "svg#eu.example"), "phx-click")
    assert html =~ "width: 32px"
    assert html =~ "height: 32px"
    assert html =~ "border-radius: 50%"
    assert html =~ "box-shadow:"
    assert html =~ "opacity: 0.8"
    assert html =~ ~s|preserveAspectRatio="xMidYMid slice"|
    refute html =~ ~s|code="EU"|
  end

  test "the fallback supports the same styling without a wrapper" do
    html =
      render_component(&Flagpack.flag/1,
        code: nil,
        fallback: :globe,
        wrapper: false,
        label: "Unknown",
        shape: :square,
        size: :lg
      )

    refute html =~ "<div"
    assert html =~ ~s|aria-label="Unknown"|
    assert html =~ "aspect-ratio: 1 / 1"
    assert html =~ "width: 3rem"
  end

  defp sample(assigns) do
    ~H"""
    <Flagpack.de id="de" data-test="example" aria-label="Germany" aria-describedby="more" />
    <Flagpack.flag
      code="EU"
      id="eu"
      class="example"
      wrapper={false}
      shape={:circle}
      size={32}
      shadow
      phx-click="choose"
      style="opacity: 0.8"
    />
    """
  end
end
