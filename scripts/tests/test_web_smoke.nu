#!/usr/bin/env nu
# ── TokenBurn · test_web_smoke.nu ────────────────────────────────────────────
use std/assert
use runner.nu *
use ../ci/web_smoke.nu is-live-page

def "test web_smoke: the live page starts the runtime" [] {
    assert (is-live-page "<script>topcoat::shard::start(1)</script>")
    assert (not (is-live-page "<meta http-equiv=refresh>"))
}

def main [] { run-tests }
