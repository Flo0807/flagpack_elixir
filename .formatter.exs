# Used by "mix format"
[
  # The supported LiveView 0.x releases require EEx expressions in tag bodies.
  migrate_eex_to_curly_interpolation: false,
  line_length: 120,
  import_deps: [:phoenix],
  plugins: [Phoenix.LiveView.HTMLFormatter],
  inputs: ["*.{heex,ex,exs}", "{config,lib,test}/**/*.{heex,ex,exs}"]
]
