#!/usr/bin/env nu
# ──────────────────────────────────────────────────────────────────────────────
# TokenBurn — the web dashboard really comes up live
# ──────────────────────────────────────────────────────────────────────────────
# Starts tokenburn-web alone (no assets next to it, an empty HOME), as `cargo install` or
# a copied binary would run, and checks it unpacks its built-in browser runtime and serves
# the live page and the API.
#
# Usage: nu scripts/ci/web_smoke.nu [--build] [--port 3999]
# ──────────────────────────────────────────────────────────────────────────────

# Does `text` (the page) start Topcoat's browser runtime?
export def is-live-page [text: string]: nothing -> bool {
    $text | str contains "topcoat::shard::start"
}

def main [--build, --port: int = 3999] {
    if $build { ^cargo build --release -p tokenburn-web }
    let exe = ("target/release/tokenburn-web" | path expand)
    let home = mktemp --directory
    let log = $home | path join web.log
    let env_vars = {HOME: $home, LOCALAPPDATA: $home, XDG_CACHE_HOME: ($home | path join cache), TOKENBURN_CONFIG_DIR: ($home | path join config)}
    let job = job spawn { with-env $env_vars { ^$exe --port $port --no-open out+err> $log } }
    mut up = false
    for _ in 1..30 {
        if (try { http get $"http://127.0.0.1:($port)/api/health" | ignore; true } catch { false }) { $up = true; break }
        sleep 1sec
    }
    let page = if $up { http get --raw $"http://127.0.0.1:($port)/" } else { "" }
    let report = if $up { try { http get $"http://127.0.0.1:($port)/api/report" | ignore; 0 } catch { 1 } } else { 1 }
    # `job kill` cannot reach the child process of the job: stop the server by name.
    ps | where name =~ '^tokenburn-web(\.exe)?$' | each {|p| kill --force $p.pid } | ignore
    try { job kill $job }
    let text = if ($log | path exists) { open --raw $log } else { "" }
    rm -rf $home
    if not $up { print -e $"❌ the server never answered\n($text)"; exit 1 }
    if not (is-live-page $page) { print -e $"❌ live mode is not active\n($text)"; exit 1 }
    if not ($text | str contains "(live)") { print -e $"❌ the server did not log live mode\n($text)"; exit 1 }
    if $report != 0 { print -e "❌ /api/report failed"; exit 1 }
    print "✅ the dashboard comes up live from the single binary"
}
