defmodule Flagpack.CatalogTest do
  use ExUnit.Case, async: true

  alias Flagpack.Country

  test "contains every ISO country with a renderable asset except BES" do
    entries = Flagpack.all()

    assert length(entries) == 258
    assert Enum.count(entries, &(&1.kind == :iso)) == 248
    assert Enum.count(entries, &(&1.kind == :regional)) == 8
    assert Enum.count(entries, &(&1.kind == :special)) == 2
    assert Enum.all?(entries, &match?(%Country{}, &1))

    for flag <- entries, flag.kind == :iso do
      assert {:ok, ^flag} = Flagpack.fetch(flag.alpha2)
      assert {:ok, ^flag} = Flagpack.fetch(flag.alpha3)
      assert {:ok, ^flag} = Flagpack.fetch(flag.numeric)
      assert {:ok, ^flag} = Flagpack.fetch(String.to_integer(flag.numeric))
    end

    refute Flagpack.available?("BQ")
    refute Flagpack.available?("BES")
    refute Flagpack.available?(535)
  end

  test "uses alpha-2 components and keeps legacy aliases" do
    assert {:ok, %Country{component: :us, legacy_component: :usa, asset: "USA"}} =
             Flagpack.fetch(:us)

    assert Flagpack.fetch(:usa) == Flagpack.fetch("USA")
    assert Flagpack.fetch(:ad) == Flagpack.fetch("AND")
    assert Flagpack.fetch(:gb_sct) == Flagpack.fetch("GB-SCT")

    assert {:ok, %Country{component: :gb, alpha2: "GB", numeric: "826"}} =
             Flagpack.fetch(:gb)

    assert {:ok, %Country{component: :kn, numeric: "659"}} = Flagpack.fetch("KNA")

    assert {:ok, %Country{component: :mc, numeric: "492", asset: "MCO"}} =
             Flagpack.fetch("mco")

    assert {:ok, %Country{component: :au, numeric: "036"}} = Flagpack.fetch(" au ")
  end

  test "regional and special artwork is not presented as ISO metadata" do
    assert {:ok, %Country{alpha2: nil, alpha3: nil, numeric: nil, asset: "GB-UKM"}} =
             Flagpack.fetch(:gb_ukm)

    assert {:ok, %Country{component: :eu, kind: :special, alpha2: nil}} = Flagpack.fetch("EU")
    assert {:ok, %Country{component: :rainbow, kind: :special}} = Flagpack.fetch(:rainbow)

    refute Flagpack.to_alpha2(:eu)
    refute Flagpack.to_alpha3(:gb_sct)
    assert Flagpack.to_alpha2(:usa) == "US"
    assert Flagpack.to_alpha3(:us) == "USA"
  end

  test "normalizes string and integer identifiers without creating atoms" do
    assert Flagpack.fetch("  uSa  ") == Flagpack.fetch(:us)
    assert Flagpack.fetch("  gb_sct  ") == Flagpack.fetch(:gb_sct)
    assert Flagpack.fetch(840) == Flagpack.fetch("USA")
    assert Flagpack.fetch(4) == Flagpack.fetch("AFG")

    for code <- [-1, 1000, %{}, nil, "", " ", "not-a-country"] do
      assert Flagpack.fetch(code) == :error
    end
  end

  test "returns sorted ISO code lists" do
    assert length(Flagpack.codes(:alpha2)) == 248
    assert length(Flagpack.codes(:alpha3)) == 248
    assert length(Flagpack.codes(:numeric)) == 248
    assert Flagpack.codes(:alpha2) == Enum.sort(Flagpack.codes(:alpha2))
    assert "US" in Flagpack.codes(:alpha2)
    assert "USA" in Flagpack.codes(:alpha3)
    assert "840" in Flagpack.codes(:numeric)
    refute "BQ" in Flagpack.codes(:alpha2)
  end
end
