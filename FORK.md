# Kairos, the Oracle's engine

Published as https://github.com/VSHT3/oracle (GPL-3.0-only); push every change there before it ships.

A fork of Kairos (https://github.com/FirePlank/5d-chess-engine, GPL-3.0-only), forked at
d30f6a6b50306697280ab572a16ea9a768e5780e, with 5D Chess Lab's browser wrapper (`wasm/`, from
https://github.com/FirePlank/5d-chess-lab at da6075ba640dd1bdcc2bab90227cce9bc98ca8da). Built
for the site by `scripts/kairos-build.sh`. Every change from upstream is listed here, with how it
was measured against the unchanged engine.

## Changes
- `FullTime` (on): with a fixed movetime, another depth is started while time is left, instead
  of only when it can finish; the deadline aborts it and its best action so far counts. The
  site pays the movetime either way; upstream stopped after about two thirds of it.
