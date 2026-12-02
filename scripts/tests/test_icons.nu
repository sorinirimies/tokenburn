#!/usr/bin/env nu
# ── TokenBurn · test_icons.nu ────────────────────────────────────────────────────
# scripts/icons.nu: the variants of the master artwork and the files it writes.

use std/assert
use runner.nu *
use ../icons.nu [SIZES WINDOW_ICON_SIZE EXE_ICON_ASSETS WEB_SVG variant kind-for outputs]

const ROOT = path self ../..
const ID = "tokenburn"
const GUI = "crates/tokenburn-gui/assets"

def master []: nothing -> string { open --raw ($ROOT | path join assets icons $"($ID).svg") }

def "test icons: the master marks the blocks the variants edit" [] {
    for b in [construction detail mark rim] {
        assert ((master) | str contains $"<!-- ($b):start -->") $"($b) start"
        assert ((master) | str contains $"<!-- ($b):end -->") $"($b) end"
    }
}

def "test icons: small drops the fine blocks and keeps the mark" [] {
    let small = variant (master) small
    assert (not ($small | str contains "construction:start"))
    assert (not ($small | str contains "detail:start"))
    assert ($small | str contains "mark:start")
    assert equal (kind-for 16 false) "small"
    assert equal (kind-for 48 false) "full"
}

def "test icons: every generated file is committed" [] {
    for f in (outputs $ID $GUI) { assert ($ROOT | path join $f | path exists) $"($f) exists: run `just icons`" }
    for n in $SIZES { assert ($ROOT | path join assets icons $"($ID)-($n).png" | path exists) $"($n) px png" }
}

def "test icons: the window icon is raw rgba of its size" [] {
    let f = $ROOT | path join $GUI $"($ID)-($WINDOW_ICON_SIZE).rgba"
    assert equal (ls $f | get size.0 | into int) ($WINDOW_ICON_SIZE * $WINDOW_ICON_SIZE * 4)
}

def "test icons: every exe icon and the web svg are copies of the generated ones" [] {
    let ico = open --raw ($ROOT | path join packaging windows $"($ID).ico")
    for d in ([$GUI] ++ $EXE_ICON_ASSETS) {
        assert ((open --raw ($ROOT | path join $d $"($ID).ico")) == $ico) $"($d)/($ID).ico is stale: run `just icons`"
        let build = open --raw ($ROOT | path join ($d | path dirname) build.rs)
        assert ($build | str contains $"assets/($ID).ico") $"($d | path dirname)/build.rs embeds the icon"
    }
    assert ((open --raw ($ROOT | path join $WEB_SVG)) == (master)) $"($WEB_SVG) is stale: run `just icons`"
}

# ── Main ────────────────────────────────────────────────────────────────────

def main [] { run-tests }
