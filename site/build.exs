# Use the repository toolchain. The static site needs no Mix dependencies.
Code.require_file("../lib/flagpack/country.ex", __DIR__)
Code.require_file("../lib/flagpack/catalog.ex", __DIR__)

defmodule Site do
  @base "https://flagpack.dev/"
  @repository "https://github.com/Flo0807/flagpack_elixir"

  def escape(text) do
    text
    |> String.replace("&", "&amp;")
    |> String.replace("<", "&lt;")
    |> String.replace(">", "&gt;")
    |> String.replace("\"", "&quot;")
  end

  defp template(file, assigns) do
    EEx.eval_file(Path.join([__DIR__, "templates", file <> ".eex"]), assigns: assigns)
  end

  defp schema(page, assigns) do
    package = %{
      "@id" => @base <> "#package",
      "@type" => "SoftwareSourceCode",
      "name" => "Flagpack",
      "version" => assigns.version,
      "programmingLanguage" => "Elixir",
      "codeRepository" => @repository,
      "license" => @repository <> "/blob/" <> assigns.version <> "/LICENSE",
      "sameAs" => ["https://hex.pm/packages/flagpack", "https://hexdocs.pm/flagpack/#{assigns.version}/Flagpack.html"]
    }

    site = %{"@id" => @base <> "#website", "@type" => "WebSite", "name" => "Flagpack for Elixir", "url" => @base}

    document = %{
      "@type" => page.type,
      "@id" => page.url <> "#page",
      "url" => page.url,
      "name" => page.title,
      "description" => page.description,
      "inLanguage" => "en",
      "about" => %{"@id" => package["@id"]},
      "isPartOf" => %{"@id" => site["@id"]}
    }

    JSON.encode!(%{"@context" => "https://schema.org", "@graph" => [site, package, document]})
    |> String.replace("<", "\\u003c")
  end

  def render(output, entries, version) do
    assigns = %{
      base: @base,
      flags: entries,
      count: length(entries),
      version: version,
      iso_count: Enum.count(entries, &(&1.kind == :iso)),
      contact: File.read!(Path.join(__DIR__, "templates/contact.html")),
      inputs: File.read!(Path.join(__DIR__, "templates/inputs.html")),
      globe: File.read!(Path.join(__DIR__, "templates/globe.html"))
    }

    pages = [
      {"gallery", "CollectionPage", "Flagpack – SVG flags for Elixir and Phoenix LiveView",
       "Browse #{assigns.count} SVG flags by country name or ISO code. Preview flags and copy ready-to-use HEEx components for Phoenix and LiveView."},
      {"docs", "TechArticle", "Flagpack documentation – Install and use flags in Phoenix",
       "Install Flagpack for Elixir, render static and dynamic flags in HEEx, handle unknown codes and add styling and accessible labels."},
      {"playground", "WebPage", "Flagpack playground – Style SVG flags in HEEx",
       "Try Flagpack shapes, sizes, borders, shadows and fallbacks in a live Phoenix flag preview. Copy the generated HEEx into your template."},
      {"reference", "CollectionPage", "Flagpack reference – ISO country codes and HEEx components",
       "Find alpha-2, alpha-3 and numeric ISO codes, regional identifiers and HEEx component names for all #{assigns.count} flags. Download the catalog as JSON."},
      {"legal-notice", "WebPage", "Legal Notice – Flagpack for Elixir",
       "Find the site operator, editorial contact and contact details for the Flagpack for Elixir documentation."},
      {"privacy-policy", "WebPage", "Privacy Policy – Flagpack for Elixir",
       "Learn how the Flagpack documentation uses GitHub Pages, handles playground inputs and remembers your theme, and how to exercise your privacy rights."}
    ]

    urls =
      for {page, type, title, description} <- pages do
        path = if page == "gallery", do: "", else: page <> "/"
        root = if path == "", do: "./", else: "../"
        info = %{page: page, type: type, title: title, description: description, url: @base <> path, root: root}
        data = Map.merge(assigns, info)
        content = template(page <> ".html", data)
        layout = template("layout.html", Map.merge(data, %{content: content, schema: schema(info, assigns)}))
        dir = Path.join(output, path)
        File.mkdir_p!(dir)
        File.write!(Path.join(dir, "index.html"), layout)
        "  <url><loc>#{info.url}</loc></url>\n"
      end

    File.write!(Path.join(output, "sitemap.xml"), [
      ~s(<?xml version="1.0" encoding="UTF-8"?>\n<urlset xmlns="http://www.sitemaps.org/schemas/sitemap/0.9">\n),
      urls,
      "</urlset>\n"
    ])

    File.write!(Path.join(output, "robots.txt"), "User-agent: *\nAllow: /\n\nSitemap: #{@base}sitemap.xml\n")
    File.write!(Path.join(output, "llms.txt"), template("llms.txt", assigns))
  end
end

root = Path.dirname(__DIR__)
output = Path.join(root, "tmp/pages")
source = Path.join(__DIR__, "public")
flags_dir = Path.join(root, "assets/flags")
[_, version] = Regex.run(~r/@version\s+"([^"]+)"/, File.read!(Path.join(root, "mix.exs")))

entries =
  Enum.sort_by(Flagpack.Catalog.all(), fn flag ->
    flag.name |> String.normalize(:nfd) |> String.replace(~r/\p{M}/u, "") |> String.downcase()
  end)

expected = Enum.map(entries, &"#{&1.asset}.svg") |> Enum.sort()
files = File.ls!(flags_dir) |> Enum.filter(&String.ends_with?(&1, ".svg")) |> Enum.sort()

if expected == [] or files != expected do
  raise "Flag catalog mismatch. Missing #{inspect(expected -- files)}, unexpected #{inspect(files -- expected)}"
end

catalog = JSON.encode!(%{version: version, flags: Enum.map(entries, &Map.from_struct/1)})

File.rm_rf!(output)
File.mkdir_p!(Path.dirname(output))
File.cp_r!(source, output)
File.mkdir_p!(Path.join(output, "flags"))

for file <- files do
  File.cp!(Path.join(flags_dir, file), Path.join([output, "flags", file]))
end

File.cp!(Path.join(root, "LICENSE"), Path.join(output, "LICENSE.txt"))
Site.render(output, entries, version)
File.write!(Path.join(output, "catalog.json"), catalog)
File.write!(Path.join(output, ".nojekyll"), "")
File.write!(Path.join(output, "catalog.js"), ["window.FLAGPACK = ", catalog, ";\n"])
IO.puts("Built #{length(entries)} flags for Flagpack #{version} in #{output}")
