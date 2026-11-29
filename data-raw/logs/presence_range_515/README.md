# Six presence cells from the native-range literature (#515, 2026-11-29)

Read for backlog move 22 (#534). The owner confirmed each decision at the move's plan
gate on 2026-11-29: all six cells keep the value bcfishpass's copy gives them, so no
overlay row and no output token moves. The decisions and reasons are the six `#515`
rows of `configs/default/wsg_species_presence_review.csv`; the write-up is
`research/species_presence.md`, "The six cells left to the literature".

**Sources.**

- McPhail and Carveth (1993), *Field Key to the Freshwater Fishes of British Columbia*
  (Zotero `mcphail_carveth1993FieldKey`, OCR'd PDF): the Mackenzie, Yukon and Columbia
  regional introductions and keys. McPhail (2007) is not in the library.
- "Provincial Fish Ranges - Generalized" (`WHSE_FISH.FISS_FISH_RANGES_SP`, BC public WFS,
  read 2026-11-29). The "Watersheds" version is a BC Geographic Warehouse custom download
  only, with no WFS. Neither is independent of the records.

**Files.**

- `ranges_six.R` → `ranges_six.csv`: the share of each group's polygon under each range
  code for the species in question (CT, WCT and CCT for the two cutthroat cells).
- `ranges_liard.R` → `ranges_liard.csv`: rainbow trout range codes over every BC Liard
  group (`wsg_regions.csv` code `200.692231`), beside the RB cell of bcfishpass's copy of
  the presence table, without `default`'s overlay (which removes RB in LPRO and UPET).

Both read group polygons from local fwapg and run from the repository root.
