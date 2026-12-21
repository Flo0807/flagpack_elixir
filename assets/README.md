# Flag assets

The SVGs in `assets/flags` are standalone 32×24 (4:3) flag drawings used by
Flagpack.

## Pinned upstream assets

These assets were imported from
[Yummygum/flagpack-core](https://github.com/Yummygum/flagpack-core), directory
`lib/flags/l`, at commit
`6e57695337a46831d3772ab4945d7a7f8e25d5c1`. The targeted import is repeatable
with [`scripts/import_flagpack_assets.sh`](../scripts/import_flagpack_assets.sh).

The following files are sourced from that revision:

`CCK.svg`, `CIV.svg`, `HRV.svg`, `KOR.svg`, `NZL.svg`, `PRK.svg`,
`VIR.svg`, and `ERI.svg`.

`SYR.svg` is an original Flagpack vector override. It depicts the modern Syrian
flag (green, white with three red stars, and black), since the pinned upstream
asset still depicts the former flag.

The upstream SVGs are available under the Yummygum MIT notice appended to the
repository [`LICENSE`](../LICENSE).

Run `scripts/import_flagpack_assets.sh` from the checkout, review the SVG
changes and run `mix build` and `mix test` before committing. The script
stages all downloads before replacing any tracked artwork.

`VGB.svg` keeps the coat of arms from the original Flagpack drawing.
The pinned upstream version omits it. Four invalid mask references were
removed from the original artwork.
