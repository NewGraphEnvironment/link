# Eleven salmon and steelhead presence cells from the literature (link#590, #553)

**Question.** The first presence review (2026-11-01) kept eleven salmon and
steelhead cells absent although each has records, pending a literature review.
For each: is the species native there, a stray or introduced, and do the records
show a population?

**Rule** (owner, #553's plan gate, 2026-12-12): a cell is present only where a
source names a native population in the group, or the records show spawning or a
population (several years at several sites); a stray or an introduction stays
absent. McPhail (2007) was not waited for.

**Sources held** (2026-12-13). McPhail (2007) is in neither the Zotero library
nor the knowledge repository's stores, and is owed.

- McPhail and Carveth (1993), *Field Key to the Freshwater Fishes of British
  Columbia* (Zotero `44PTFGQ3`, OCR'd PDF `7X6WHQKN`). Cited by PDF page: the OCR
  kept no printed page numbers (the Yukon region opens on PDF p. 120, printed
  p. 115). Its distribution tables lost their cells in OCR.
- "Provincial Fish Ranges - Generalized" (`WHSE_FISH.FISS_FISH_RANGES_SP`, BC
  public WFS, read 2026-12-13): `ranges_eleven.R` → `ranges_eleven.csv`, the share
  of each group under each range code. Not independent of the records.
- Roberge et al. (2002) and Ford et al. (1995) were searched and give no
  group-scale statement for these cells.
- The records: `presence_check_516/measures.csv` and their life stages in
  `bcfishobs.observations` (where the records give a life stage, none is a spawning stage).

**Calls** (`calls.csv`: each call, its source quote and page, the range layer and
the records). `decide.py` writes them into the tracker and the overlay and refuses
to run twice.

| cell | call | why |
|---|---|---|
| KUSR CH | **added** | the *Field Key* (PDF p. 124): in BC's Yukon, chinook "spawns in tributaries of Bennett and Teslin lakes"; Bennett Lake is in KUSR |
| ATLL CH | kept absent | the *Field Key* names Bennett and Teslin lakes' tributaries, not Atlin's; one 1977 rearing record |
| TESR CM | kept absent | the *Field Key* (p. 124): the "early report from Teslin Lake is now in doubt"; records mostly in lakes |
| TUTR ST | kept absent | no source names steelhead in the Yukon system; no range |
| OKAN ST | kept absent | the *Field Key* names only sockeye as anadromous spawners in the BC Okanagan (p. 83); no source names a steelhead population |
| SIML ST | kept absent | no source names a steelhead population; one record, in a lake |
| BEAV, LIAR, LMUS CM | kept absent | the *Field Key* (p. 96) names "a sporadic run of chum salmon … in the lower Liard"; the owner read a sporadic run as no population a group can be marked for (2026-12-13), and each group holds one record |
| ULRD CH, CM | kept absent | upper Liard, above the canyon's velocity barrier (pp. 95-96); no source names salmon there |

Every call is provisional until McPhail (2007) is read. KUSR CH promotes the salmon
group there (CM, CO, PK, SK cut at their barriers, not classified).
