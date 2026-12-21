# Flagpack documentation

The static site combines the gallery, HEEx playground and guide. Edit the
frontend in `site/public/` and the guide in `site/guide.html`. The build reads
the package version from `mix.exs`, loads the Elixir catalog and checks the SVG
filenames against it. Fonts and their licenses ship with the site.

## Local development

Use the repository's `.tool-versions`. The builder uses the standard JSON
module from Elixir 1.18 or later. Run these commands from the repository root.

```sh
elixir site/build.exs
python3 -m http.server 4180 --bind 127.0.0.1 --directory tmp/pages
```

Open [the gallery](http://127.0.0.1:4180/) and run the build again after edits.
The build replaces `tmp/pages/` and needs no Mix or npm dependencies.
Use relative asset paths and hash links so the site works under
`/flagpack_elixir/` without server-side rewrites.

## GitHub Pages

In **Settings → Pages → Build and deployment**, select **GitHub Actions**
as the source before the first deployment.

The [Documentation workflow](../.github/workflows/pages.yml) builds the site,
checks JavaScript and uploads a Pages artifact on pull requests that touch
site inputs. Only the deploy job receives Pages write and OIDC permissions.
It runs after a successful build on qualifying pushes to `main` or a manual
run on `main`. To redeploy, choose **Actions → Documentation → Run workflow**
and select `main`.

After deployment, check the [gallery](https://flo0807.github.io/flagpack_elixir/),
[playground](https://flo0807.github.io/flagpack_elixir/#playground/EU) and
[guide](https://flo0807.github.io/flagpack_elixir/#docs).
