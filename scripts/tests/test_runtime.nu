#!/usr/bin/env nu
# ── TokenBurn · test_runtime.nu ──────────────────────────────────────────────
# The built-in browser runtime (crates/tokenburn-web/runtime/topcoat.js).

use std/assert
use runner.nu *
use ../ci/check_runtime.nu locked-version

def "test runtime: the topcoat version is read from the lockfile" [] {
    let lock = "[[package]]\nname = \"topcoat-core\"\nversion = \"9.9.9\"\n\n[[package]]\nname = \"topcoat\"\nversion = \"0.10.0\"\n"
    assert equal (locked-version $lock) "0.10.0"
    assert equal (locked-version "") ""
}

def "test runtime: the committed script is a topcoat runtime" [] {
    let js = open --raw ($env.FILE_PWD | path join .. .. crates tokenburn-web runtime topcoat.js)
    assert (($js | str length) > 10000)
}

def main [] { run-tests }
