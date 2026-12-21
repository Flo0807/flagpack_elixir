# Publishing Flagpack

The [CI workflow](workflows/ci.yml) runs the test suite on pushes and published
GitHub releases. Only a published release can start the `publish` job, and only
after `ci` passes. The job uses [Hex Workload Identity](https://hex.pm/docs/workload-identity)
to publish the package and HexDocs with a short-lived token.

## One-time setup

1. Create the [GitHub environment](https://github.com/Flo0807/flagpack_elixir/settings/environments)
   `hex-publish` **before** granting it access on Hex. Under **Deployment branches
   and tags**, choose **Selected branches and tags** and add a tag rule for
   `*.*.*` to match release tags such as `0.6.1`. Leave branch rules empty.
   Consider requiring a reviewer to approve deployments.
2. As a [flagpack](https://hex.pm/packages/flagpack) owner with two-factor
   authentication enabled, open **Settings → Workload identities** on Hex
   and add a GitHub Actions identity with these values.

   | Field | Value |
   | --- | --- |
   | Repository owner | `Flo0807` |
   | Repositories | `flagpack_elixir` |
   | Workflow | `ci.yml` |
   | Environment | `hex-publish` |

3. Remove the obsolete `HEX_API_KEY` repository secret after migration.
   Keep the publish job free of Hex credentials. They take precedence over OIDC.

## Verify a release

Publish a GitHub release from the tested commit using the version in
`mix.exs` as the tag, without a `v` prefix. A tag push alone runs tests only.

Check for `Authenticated with Workload Identity` in the publish log. Verify the
version and provenance on [Hex](https://hex.pm/packages/flagpack) and open the
corresponding [HexDocs](https://hexdocs.pm/flagpack/). If the exchange fails,
check the four identity fields above against the release workflow and environment.
