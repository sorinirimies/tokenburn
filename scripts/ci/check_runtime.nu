#!/usr/bin/env nu
# ──────────────────────────────────────────────────────────────────────────────
# TokenBurn — is the built-in browser runtime the one Topcoat ships?
# ──────────────────────────────────────────────────────────────────────────────
# crates/tokenburn-web/runtime/topcoat.js is compiled into tokenburn-web (see
# src/runtime_bundle.rs). It must be the script `topcoat asset bundle` writes for the
# Topcoat version in Cargo.lock, or the live dashboard breaks after an upgrade.
#
# Usage: nu scripts/ci/check_runtime.nu [--update]
#   --update   overwrite the committed script with the freshly bundled one
#
# Needs topcoat-cli matching Cargo.lock (cargo install topcoat-cli --version 0.10.0 --locked).
# ──────────────────────────────────────────────────────────────────────────────

const COMMITTED = "crates/tokenburn-web/runtime/topcoat.js"

# The version of the `topcoat` package locked in Cargo.lock.
export def locked-version [lock: string]: nothing -> string {
    $lock | parse --regex '(?m)^name = "topcoat"\nversion = "(?<v>[^"]+)"' | get -o 0.v | default ""
}

def main [--update] {
    let locked = locked-version (open --raw Cargo.lock)
    let cli = (do { ^topcoat --version } | complete)
    if $cli.exit_code != 0 {
        print -e $"❌ topcoat CLI not found: cargo install topcoat-cli --version ($locked) --locked"
        exit 1
    }
    let cli_v = $cli.stdout | str trim | split row " " | last
    if $cli_v != $locked {
        print -e $"❌ topcoat-cli ($cli_v) does not match topcoat ($locked) in Cargo.lock"
        exit 1
    }
    let out = (mktemp --directory)
    ^topcoat asset bundle --release --package tokenburn-web --out $out
    let js = (glob ($out | path join "topcoat-*.js") | first)
    let fresh = open --raw $js | hash sha256
    let have = open --raw $COMMITTED | hash sha256
    if $fresh == $have {
        print $"✅ ($COMMITTED) is Topcoat ($locked)'s runtime"
    } else if $update {
        cp $js $COMMITTED
        print $"✅ updated ($COMMITTED) to Topcoat ($locked)"
    } else {
        print -e $"❌ ($COMMITTED) differs from Topcoat ($locked)'s runtime: nu scripts/ci/check_runtime.nu --update"
        exit 1
    }
    rm -rf $out
}
