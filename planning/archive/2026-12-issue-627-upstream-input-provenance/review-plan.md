# Plan review for #627 (Plan agent, 2026-12-19)

Blockers raised: 3
Owner forks: 0

Reviewed against d00466a2 while the rewrite was in flight. Each finding was probed before it was folded.

| finding | verdict |
|---|---|
| B1 bcfishobs paragraph, not only the row | folded by the rewrite; added that older rows hold checkout SHAs |
| B2 a probe replaces an FWA loader row on a row-count change | folded (`lnk_artifact_record()` ON CONFLICT) |
| B3 Related entries for #264 and #266 stale | folded |
| vintages; "two consequences"; line refs; unpinned load | folded by the rewrite |
| `bcdata.log` covers bc2pg loads only | folded |
| WFS fallback path named only in notes | folded |
| "insufficient" probe, "derived" schema, "genuine obstacle" | folded |
| header's "neither fact is visible" and what was not re-checked | folded |
| bcfp tiers differ; reference, not input; views and stamp read apart | folded |
| md5 is not a version; absent before #465 | folded |
| wrapper rows do not prove the FWA data | folded |
| launch gate does not check the commit was pushed | folded |
| wet discharge missing from the table | folded |
| cyphers' FWA rows are probes of image-restored tables | declined: an inference about infrastructure, not a statement the file makes |
| the wrapper's trace holds the database password at a path git does not ignore | confirmed; the file says not to commit a trace; the code fix is out of scope, an issue drafted for the owner |

## Files the plan names

research/upstream_input_provenance.md
research/README.md
