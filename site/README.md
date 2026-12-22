# Flagpack documentation

The build renders six HTML pages from the EEx templates in `site/templates/`.
Edit the guide in `docs.html.eex` and the shared styles and scripts in
`site/public/`. The builder reads the package version from `mix.exs`, loads
the Elixir catalog and checks the SVG filenames against it. Fonts and their
licenses ship with the site.

The [legal notice](templates/legal-notice.html.eex) and
[privacy policy](templates/privacy-policy.html.eex) share the operator’s
[contact details](templates/contact.html). Review the policy and its date
when changing hosting, browser storage or data collection.

## Local development

Use the repository's `.tool-versions`. The builder uses the standard JSON
module from Elixir 1.18 or later. Run these commands from the repository root.

```sh
elixir site/build.exs
python3 site/check.py
node --test site/analytics.test.mjs
python3 -m http.server 4180 --bind 127.0.0.1 --directory tmp/pages
```

Open [the gallery](http://127.0.0.1:4180/) and run the build again after edits.
The build replaces `tmp/pages/` and needs no Mix or npm dependencies.
Use Python 3.10 or later and Node.js 20 or later for the offline checks.

## Search and reference data

Keep links and asset paths relative for local previews and production.
Directory URLs identify each page. Fragments select
sections, reference rows and interactive previews. The gallery and code
reference include the entire catalog in HTML even when JavaScript is off.

The builder generates `robots.txt`, `sitemap.xml`, a Markdown index in `llms.txt`
and a versioned snapshot in `catalog.json`. These files, the canonical URLs,
social previews and JSON-LD use the production URL from `site/build.exs`.
If the site moves, update that URL, the expected base in `site/check.py`
and the README links together.

## GitHub Pages

In **Settings → Pages → Build and deployment**, select **GitHub Actions**
as the source. Set the custom domain to `flagpack.dev` in the same settings
and enforce HTTPS. GitHub Pages redirects `www.flagpack.dev` to the apex
when both DNS records point to Pages. Keep GitHub’s domain verification TXT
record in DNS. This Actions deployment does not need a repository CNAME file.

The [Documentation workflow](../.github/workflows/pages.yml) builds the site,
validates the generated HTML, checks JavaScript and uploads a Pages artifact
on pull requests that touch site inputs. Only the deploy job receives Pages write and OIDC permissions.
It runs after a successful build on qualifying pushes to `main` or a manual
run on `main`. To redeploy, choose **Actions → Documentation → Run workflow**
and select `main`.

After deployment, check the [gallery](https://flagpack.dev/),
[playground](https://flagpack.dev/playground/#EU),
[guide](https://flagpack.dev/docs/) and
[reference](https://flagpack.dev/reference/#de).
