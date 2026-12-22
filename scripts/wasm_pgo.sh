#!/usr/bin/env bash
# The browser modules optimised with a profile: same search, about 5% more nodes per second in V8 on
# an M3 (one thread, three position sets: +4%, +5%, +7%). WebAssembly cannot be profiled with the
# stock toolchain, so the profile is taken from a native build and applied to the wasm one. The
# symbols match because both compile the crate with the same metadata, by rustc directly (cargo mixes
# the target into it); the few functions whose code differs by target are left unprofiled.
#   scripts/wasm_pgo.sh <out dir>   -> <out dir>/oracle.wasm, <out dir>/oracle-threads.wasm
# Needs the two wasm targets and llvm-tools (`rustup component add llvm-tools`).
set -euo pipefail
cd "$(dirname "$0")/.."
out=$(mkdir -p "$1" && cd "$1" && pwd)
P=target/wasm-pgo; rm -rf $P; mkdir -p $P/native $P/raw $P/wasm; P=$(cd $P && pwd)
export CARGO_PKG_VERSION CARGO_MANIFEST_DIR=$PWD
CARGO_PKG_VERSION=$(sed -n 's/^version = "\(.*\)"/\1/p' Cargo.toml | head -1)
common=(--edition 2024 -C opt-level=3 -C panic=abort -C codegen-units=1 -C metadata=pgo -A warnings)
# The slider tables by magic multiplication on both sides, as wasm has them.
rustc --edition 2024 build.rs -o $P/build
OUT_DIR=$P/native CARGO_CFG_TARGET_ARCH=x86_64 CARGO_CFG_TARGET_FEATURE= $P/build > /dev/null
OUT_DIR=$P/wasm CARGO_CFG_TARGET_ARCH=wasm32 CARGO_CFG_TARGET_FEATURE= $P/build > /dev/null
native=(-C profile-generate=$P/raw)
[ "$(uname -m)" = x86_64 ] && native+=(-C target-cpu=x86-64 -C target-feature=+popcnt,+lzcnt,+bmi1)
OUT_DIR=$P/native rustc "${common[@]}" "${native[@]}" --crate-name kairos --crate-type rlib src/lib.rs -o $P/native/libkairos.rlib
OUT_DIR=$P/native rustc "${common[@]}" "${native[@]}" --crate-name ktools src/bin/ktools.rs -C lto=fat --extern kairos=$P/native/libkairos.rlib -o $P/native/ktools
for f in data/pgo_train.g data/bench_timeline.g data/bench_ab.g; do AB_NODES=8000 $P/native/ktools abbench $f 48 | tail -1; done
"$(ls "$(rustc --print sysroot)"/lib/rustlib/*/bin/llvm-profdata)" merge -o $P/m.profdata $P/raw/*.profraw
# The link settings of .cargo/config.toml.
build() { # <target> <out> <flags...>
  local t=$1 o=$2; shift 2
  OUT_DIR=$P/wasm rustc "${common[@]}" --target $t -C target-feature=+simd128 -C profile-use=$P/m.profdata "$@" --crate-name kairos --crate-type rlib src/lib.rs -o $P/wasm/libkairos.rlib
  rustc "${common[@]}" --target $t -C target-feature=+simd128 -C profile-use=$P/m.profdata "$@" --crate-name kairos_wasm --crate-type cdylib wasm/lib.rs -C lto=fat --extern kairos=$P/wasm/libkairos.rlib -o "$o"
}
build wasm32-wasip1 "$out/oracle.wasm" -C link-arg=-zstack-size=8388608
build wasm32-wasip1-threads "$out/oracle-threads.wasm" -C link-arg=-zstack-size=33554432 -C link-arg=--max-memory=4294967296
ls -l "$out"/oracle*.wasm
