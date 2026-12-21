# Use the repository toolchain. The static site needs no Mix dependencies.
Code.require_file("../lib/flagpack/country.ex", __DIR__)
Code.require_file("../lib/flagpack/catalog.ex", __DIR__)

root = Path.dirname(__DIR__)
output = Path.join(root, "tmp/pages")
source = Path.join(__DIR__, "public")
flags_dir = Path.join(root, "assets/flags")
[_, version] = Regex.run(~r/@version\s+"([^"]+)"/, File.read!(Path.join(root, "mix.exs")))

entries = Flagpack.Catalog.all()
expected = Enum.map(entries, &"#{&1.asset}.svg") |> Enum.sort()
files = File.ls!(flags_dir) |> Enum.filter(&String.ends_with?(&1, ".svg")) |> Enum.sort()

if expected == [] or files != expected do
  raise "Flag catalog mismatch. Missing #{inspect(expected -- files)}, unexpected #{inspect(files -- expected)}"
end

guide = File.read!(Path.join(__DIR__, "guide.html")) |> String.replace("{{version}}", version)
[before_guide, after_guide] = File.read!(Path.join(source, "index.html")) |> String.split("<!-- GUIDE -->")
catalog = JSON.encode!(%{version: version, flags: Enum.map(entries, &Map.from_struct/1)})

File.rm_rf!(output)
File.mkdir_p!(Path.dirname(output))
File.cp_r!(source, output)
File.mkdir_p!(Path.join(output, "flags"))

for file <- files do
  File.cp!(Path.join(flags_dir, file), Path.join([output, "flags", file]))
end

File.cp!(Path.join(root, "LICENSE"), Path.join(output, "LICENSE.txt"))
File.write!(Path.join(output, "index.html"), [before_guide, guide, after_guide])
File.write!(Path.join(output, ".nojekyll"), "")
File.write!(Path.join(output, "catalog.js"), ["window.FLAGPACK = ", catalog, ";\n"])
IO.puts("Built #{length(entries)} flags for Flagpack #{version} in #{output}")
