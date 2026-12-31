# Issue 717: what fish records show on the review map's large rivers, and cutthroat's flow limit

## Outcome

The review map's contracts now say what fish records show for young westslope cutthroat and bull trout on the large rivers it draws, in place of "was not checked". The owner chose to open westslope cutthroat rearing's upper flow limit (40 m³/s) in `default`, and so in every config that reads its file or fills from it: what the number rested on is not known, and young cutthroat were caught on the Elk River above it. `default` sizes by width, so nothing it draws changes. What was learned: opening a limit in the base config broke the script that fills the tuned ones, because it refused to open what was already open; and the review's findings, all in prose, came from one habit, a sentence checked against another sentence instead of the thing it describes. The settled result is [`research/habitat_baselines.md`](../../../research/habitat_baselines.md), "Westslope cutthroat's upper flow on rearing: open".

## Measurement

- **Large river the limit left out of `default_tuned`:** 896.2 km of accessible line above 40 m³/s in 14 groups (Kootenay River 282.2, Columbia 224.8, Kettle 77.5, Elk 74.3), and at most 144.5 km in SHUL and USHU. It counts lines with a flow of their own.
- **Configs:** `config_hash` moves in ten of 13, no output token moves, and the file of the review map's config is unchanged byte for byte.
- **Wrong turns:** the first count, before the park, was 2,097 km, twice the real one, because half of it is lake line the tuned builds draw already; a draft called the 896.2 km the most the change can add, though it leaves out main-stem lines whose flow is filled in, and a smaller stream could come in where a new reach connects it to spawning.

## Evidence

`data-raw/logs/cutthroat_limit_717/` (its README indexes it)

## Owed

- Build the review map's tiles again from the published review set, from a clean checkout of the merged commit, publish them, and read the published limits back, so the map shows the new words. The tiles' recipe changes, since the contract is in it; the set's does not until it is next built
- Tell the map's own repository that the fourth limit's text changed
- Build the tuned configs again before anything starts from them, since a build whose config hash is not its bundle's is refused as a source, which is now every group held under `default_tuned`. The published `default_tuned_parent` keeps the old limit until it is exported again
- Merge this before the pre-run gate of backlog move 17 (#502), or its builds of every `default`-family config are owed again

Closed by: the pull request for branch 717-say-what-fish-records-show-for-westslope
