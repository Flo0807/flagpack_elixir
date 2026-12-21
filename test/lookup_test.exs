defmodule Flagpack.LookupTest do
  use ExUnit.Case, async: true

  import Phoenix.LiveViewTest

  test "name accepts ISO codes and legacy names without creating atoms from input" do
    for code <- [:deu, :de, " de ", "DEU", "276", 276] do
      assert render_component(&Flagpack.flag/1, name: code, id: "example") ==
               render_component(&Flagpack.deu/1, id: "example")
    end

    unknown = "unknown-#{System.unique_integer([:positive])}"
    assert_raise ArgumentError, fn -> render_component(&Flagpack.flag/1, name: unknown) end
    assert_raise ArgumentError, fn -> String.to_existing_atom(unknown) end
  end

  @tag timeout: 5000
  test "unknown names and other module functions are never dispatched" do
    for value <- [:flag, :fetch, :module_info, :__info__, :unique_id, :unknown, nil, "", %{}, "ZZ"] do
      assert_raise ArgumentError, ~r/unknown flag/i, fn ->
        render_component(&Flagpack.flag/1, name: value)
      end
    end
  end
end
