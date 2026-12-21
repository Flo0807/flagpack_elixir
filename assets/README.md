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
`VIR.svg`, `ERI.svg`, `DZA.svg`, `MMR.svg`, `MYT.svg`, `CXR.svg`, and `TKL.svg`.

`SYR.svg`, `EU.svg`, and `RAINBOW.svg` are original Flagpack vectors. SYR depicts
the modern Syrian flag (green, white with three red stars, and black), since the
pinned upstream asset still depicts the former flag. EU is the blue European
Union flag with twelve gold stars, and RAINBOW is a six-stripe rainbow flag.

The collection omits an aggregate `BES.svg`. The individual Bonaire, Sint Eustatius,
and Saba flags are already available as `BQ-BO.svg`, `BQ-SE.svg`, and `BQ-SA.svg`.

The upstream SVGs are available under the Yummygum MIT notice appended to the
repository [`LICENSE`](../LICENSE).

Run `scripts/import_flagpack_assets.sh` from the checkout, review the SVG
changes and run `mix build` and `mix test` before committing. The script
stages all downloads before replacing any tracked artwork.

`VGB.svg` keeps the coat of arms from the original Flagpack drawing.
The pinned upstream version omits it. Four invalid mask references were
removed from the original artwork.
