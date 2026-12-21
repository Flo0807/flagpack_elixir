defmodule Mix.Tasks.Build do
  @moduledoc false
  use Mix.Task

  @target "lib/flagpack.ex"

  @impl true
  def run(args) do
    flags = Path.wildcard("assets/flags/*.svg") |> Enum.map(&flag/1)
    assets = Enum.map(flags, & &1.alpha)
    catalog = Enum.map(Flagpack.Catalog.all(), & &1.asset)

    if Enum.sort(assets) != Enum.sort(catalog) do
      Mix.raise(
        "Flag catalog mismatch. Missing SVGs: #{inspect(catalog -- assets)}. Unknown SVGs: #{inspect(assets -- catalog)}"
      )
    end

    {format, _opts} = Mix.Tasks.Format.formatter_for_file(@target)
    source = EEx.eval_file("assets/flagpack.eex", assigns: [flags: flags]) |> format.()

    case args do
      [] ->
        File.write!(@target, source)

      ["--check"] ->
        if File.read(@target) != {:ok, source}, do: Mix.raise("#{@target} is stale. Run mix build.")

      _ ->
        Mix.raise("Usage: mix build [--check]")
    end
  end

  defp flag(path) do
    alpha = Path.basename(path, ".svg")
    func = if alpha == "AND", do: "ad", else: alpha |> String.downcase() |> String.replace("-", "_")

    svg =
      path
      |> File.read!()
      |> artwork!()
      |> Flagpack.Helpers.templatize_ids()
      # Keep container boundaries readable when formatting minified SVGs.
      |> String.replace(~r{</?(?:svg|g|mask|defs|filter|linearGradient|radialGradient|clipPath)\b[^>]*>}, fn tag ->
        "\n" <> tag <> "\n"
      end)
      |> String.replace(~r/\n+/, "\n")
      |> String.trim()

    %{func: func, alpha: alpha, svg: svg}
  rescue
    error in ArgumentError -> Mix.raise("#{path}: #{Exception.message(error)}")
  end

  # The shared component owns the SVG root. Never discard unknown root attributes.
  defp artwork!(svg) do
    case Regex.run(~r{\A<svg xmlns="http://www.w3.org/2000/svg" fill="none" viewBox="0 0 32 24">(.+)</svg>\s*\z}s, svg) do
      [_, paths] -> paths
      _ -> raise ArgumentError, "expected the standard 32×24 SVG root"
    end
  end
end
