# The Oracle's engine

Published as https://github.com/VSHT3/oracle (GPL-3.0-only); push every change there before it ships.

A fork of Kairos (https://github.com/FirePlank/5d-chess-engine, GPL-3.0-only), level with its
eb9e1129df44 (2026-12-22, after 2.5.0; first forked at d30f6a6b), with 5D Chess Lab's browser wrapper
(`wasm/`, from https://github.com/FirePlank/5d-chess-lab at da6075ba640dd1bdcc2bab90227cce9bc98ca8da). Built
for the site by `scripts/oracle-build.sh`. Every change from upstream is listed here, with how it
was measured against the unchanged engine.

To take in upstream's newer work: `git diff <its last commit here>..<new>` in a clone of it, then
`git apply --directory=kairos` here; run the engine's tests and the site's (`oracle.test.ts`,
`review.test.ts`), and write the new commit above.

## Changes
- `FullTime` (on): with a fixed movetime, another depth is started while time is left, instead
  of only when it can finish; the deadline aborts it and its best action so far counts. The
  site pays the movetime either way; upstream stopped after about two thirds of it.
- The search for a mate in one before depth 1 takes at most 100 ms of a fixed movetime (a
  clock's share), not a quarter of it: at 3 s a turn it took 750 ms on 2 of 40 game positions,
  those with six and seven timelines. Not measured in games.
- `scripts/wasm_pgo.sh`: the browser modules optimised with a profile. The same search, +4%, +5% and
  +7% nodes a second on three position sets (Node 26 on an M3, one thread).
- For tests only: `NodesTime` (a clock that counts nodes), `sprt --nodes-new`, `ktools treegen`
  (feature `treegen`). `FlexTime` (off): a movetime as an average, up to so many percent on
  unsettled turns; +6 +/- 20 Elo over 900 games at 20,000 nodes a move on average: no gain shown.
