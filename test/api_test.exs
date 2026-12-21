defmodule Flagpack.APITest do
  use ExUnit.Case, async: true

  import Phoenix.LiveViewTest

  test "code renders alpha-2, alpha-3, numeric and special identifiers" do
    for {input, component} <- [
          {"de", :deu},
          {:DE, :deu},
          {"DeU", :deu},
          {"276", :deu},
          {"004", :afg},
          {4, :afg},
          {"AND", :ad},
          {"GB-SCT", :gb_sct},
          {:eu, :eu},
          {"rainbow", :rainbow}
        ] do
      assert render_component(&Flagpack.flag/1, code: input, id: "flag") ==
               render_component(Function.capture(Flagpack, component, 1), id: "flag")
    end
  end

  test "ambiguous and invalid inputs have explicit errors" do
    assert_raise ArgumentError, ~r/either/, fn ->
      render_component(&Flagpack.flag/1, code: "FR", name: :deu)
    end

    assert_raise ArgumentError, ~r/unknown flag/i, fn -> render_component(&Flagpack.flag/1, %{}) end
    assert_raise ArgumentError, ~r/fallback/, fn -> render_component(&Flagpack.flag/1, code: "ZZ", fallback: :flag) end
  end

  test "a missing flag can be hidden or shown as a globe" do
    for code <- ["ZZ", nil, :flag, "BES", ""] do
      assert render_component(&Flagpack.flag/1, code: code, fallback: :empty) |> String.trim() == ""
      html = render_component(&Flagpack.flag/1, code: code, fallback: :globe, id: "unknown", class: "example")

      assert [_] =
               html |> LazyHTML.from_fragment() |> LazyHTML.query("div#unknown.example > svg circle") |> Enum.to_list()
    end
  end
end
