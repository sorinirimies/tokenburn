#!/usr/bin/env nu
# Runs the macOS (x86_64-apple-darwin) Rust test binaries under Darling (https://github.com/darlinghq/darling)
# on a Linux x86_64 runner, to cut macOS-runner queue time. The binaries are cross-compiled with
# cargo-zigbuild, so no Mac is needed.
#
#   nu scripts/ci/darling_tests.nu install [--tag <tag>]                 installs Darling from its GitHub release
#   nu scripts/ci/darling_tests.nu build [--target <t>] [--package <p>]  cross-compiles test binaries (cargo zigbuild --tests), prints their paths
#   nu scripts/ci/darling_tests.nu run <exe>... [--allow-fail]           runs each under Darling, prints a summary
#
# Darling mounts the host filesystem under /Volumes/SystemRoot; `darling <abs path>` runs a binary.
# --allow-fail is the trial mode: the table is printed but the exit code is always 0.

# The test executables cargo reports for a --message-format=json run: compiler-artifact
# messages of the test profile with an executable. Deduplicated and sorted.
export def test_executables [lines: list<string>]: nothing -> list<string> {
    $lines
    | where {|l| $l starts-with "{" }
    | each {|l| $l | from json }
    | where {|m| ($m.reason? == "compiler-artifact") and ($m.profile?.test? | default false) and ($m.executable? != null) }
    | get executable
    | uniq
    | sort
}

# Counts the results ({ exe, code }) that passed (code 0) and failed.
export def summarize [results: list]: nothing -> record<passed: int, failed: int> {
    let passed = $results | where code == 0 | length
    { passed: $passed, failed: (($results | length) - $passed) }
}

def "main install" [--tag: string = "latest"] {
    let dir = mktemp --directory
    if $tag == "latest" {
        ^gh release download -R darlinghq/darling --pattern 'debs_*.zip' --dir $dir
    } else {
        ^gh release download $tag -R darlinghq/darling --pattern 'debs_*.zip' --dir $dir
    }
    let zip = glob $"($dir)/debs_*.zip"
    if ($zip | is-empty) {
        error make --unspanned { msg: $"no debs_*.zip asset found in the Darling release ($tag)" }
    }
    ^unzip -o $zip.0 -d $dir
    let debs = glob $"($dir)/**/*.deb"
    if ($debs | is-empty) {
        error make --unspanned { msg: "no .deb files found in the Darling release asset" }
    }
    # The debs are built for Ubuntu noble (24.04): run on ubuntu-24.04, install all together (metapackages depend on each other).
    ^sudo apt-get update
    ^sudo apt-get install -y ...$debs
    let v = ^darling --version | complete
    if $v.exit_code != 0 {
        error make --unspanned { msg: $"darling is not usable after install: ($v.stderr | str trim)" }
    }
    print ($v.stdout | str trim)
}

# The explicit package set prevents a new GUI crate entering this job by accident.
export def package_scope [package: list<string>]: nothing -> list<string> {
    if ($package | is-empty) {
        # The Iced GUI links AppKit/Metal, which Darling cannot run. Keep the
        # headless core, CLI, TUI and web crates explicit to avoid adding a new
        # GUI crate to this job accidentally.
        [-p tokenburn-core -p tokenburn -p tokenburn-tui -p tokenburn-web]
    } else {
        $package | each {|p| ["-p" $p] } | flatten
    }
}

def "main build" [--target: string = "x86_64-apple-darwin", --package: list<string> = []] {
    let scope = package_scope $package
    # The notification backend needs Cocoa SDK headers; real macOS CI tests it.
    let r = ^cargo zigbuild --target $target --tests --no-default-features --message-format=json ...$scope | complete
    if $r.exit_code != 0 {
        print -e $r.stderr
        $r.stdout | lines | where {|l| $l starts-with "{" } | each {|l| $l | from json } | where {|m| $m.reason? == "compiler-message" } | each {|m| print -e ($m.message.rendered? | default "") }
        error make --unspanned { msg: $"cargo zigbuild failed with exit code ($r.exit_code)" }
    }
    test_executables ($r.stdout | lines) | each {|e| print $e }
    null
}

# The host parent is mirrored into the Darling prefix so compiled-in absolute
# CARGO_BIN_EXE paths resolve without modifying the workspace itself.
export def map_paths [home: string, workspace: string]: nothing -> record {
    let parent = $workspace | path dirname
    if not ($parent | str starts-with "/") or $parent == "/" {
        error make --unspanned { msg: "workspace must have a non-root absolute parent" }
    }
    { link: $"($home)/.darling($parent)", target: $"/Volumes/SystemRoot($parent)" }
}

def "main map" [] {
    let p = map_paths $env.HOME $env.GITHUB_WORKSPACE
    mkdir ($p.link | path dirname)
    ^ln -sfn $p.target $p.link
}

# Capture build stderr even when zigbuild fails; never treat an empty build as green.
def "main build-to-files" [--dir: path = "darling-trial"] {
    mkdir $dir
    let r = (^nu $env.CURRENT_FILE build | complete)
    $r.stdout | save -f ($dir | path join executables.txt)
    $r.stderr | save -f ($dir | path join build-errors.log)
    if $r.exit_code != 0 { print -e $r.stderr; exit $r.exit_code }
    if ($r.stdout | str trim | is-empty) {
        error make --unspanned { msg: "no test executables produced" }
    }
}

# The server inherits output fds. Redirect before it is launched, not through
# a Nu pipe; keep a hard timeout and show the smoke log even on failure.
def "main smoke" [--dir: path = "darling-trial"] {
    mkdir $dir
    let log = ($dir | path join smoke.log | path expand)
    let r = (^bash -c 'timeout --kill-after=10 90 darling shell uname -a </dev/null >"$1" 2>&1' bash $log | complete)
    if ($log | path exists) { print (open --raw $log) }
    if $r.exit_code != 0 { exit $r.exit_code }
}

def "main run-from-files" [--dir: path = "darling-trial"] {
    let exes = (open --raw ($dir | path join executables.txt) | lines | where {|line| ($line | str trim) != "" })
    let r = (^nu $env.CURRENT_FILE run ...$exes | complete)
    let output = $"($r.stdout)($r.stderr)"
    $output | save -f ($dir | path join results.log)
    print $output
    if $r.exit_code != 0 { exit $r.exit_code }
}

def "main shutdown" [] {
    # The server may not exist after a failed setup; always-attempt cleanup.
    let _ = (^bash -c 'darling shutdown </dev/null >/dev/null 2>&1' | complete)
}

def "main diagnostics" [--dir: path = "darling-trial"] {
    mkdir $dir
    let uname = (^uname -smr | complete)
    let sysctl = (^sysctl kernel.apparmor_restrict_unprivileged_userns | complete)
    let filesystems = (try { open --raw /proc/filesystems } catch { "unavailable" })
    let log = $"($uname.stdout)($uname.stderr)($sysctl.stdout)($sysctl.stderr)($filesystems)"
    $log | save -f ($dir | path join diagnostics.log)
    print $log
}

# libtest `--skip` args for the tests Darling cannot run (scripts/ci/darling_skip.toml).
export def skip_args [file: path]: nothing -> list<string> {
    if not ($file | path exists) { return [] }
    (open $file).skip? | default [] | each {|s| ["--skip" $s.test] } | flatten
}

# True when `exe` is a whole binary listed under [[skip_binary]] (name, hash stripped).
# Cargo artifacts are in target/.../deps, not crate directories. Only use this
# for a unique test binary name; run rejects ambiguous skipped names.
export def binary_skipped [exe: string, file: path]: nothing -> bool {
    if not ($file | path exists) { return false }
    let skips = (open $file).skip_binary? | default []
    let name = $exe | path basename | str replace -r '-[0-9a-f]{16}$' ''
    $skips | any {|s| $s.name == $name }
}

# Do not silently ignore a stale or ambiguous binary exclusion. Cargo places
# executables in deps/, so a bare artifact name must match exactly one binary.
export def validate_binary_skips [exes: list<string>, file: path] {
    if not ($file | path exists) { return }
    let skips = (open $file).skip_binary? | default []
    for skip in $skips {
        let matches = $exes | where {|e| ($e | path basename | str replace -r '-[0-9a-f]{16}$' '') == $skip.name }
        if ($matches | length) != 1 {
            error make --unspanned { msg: $"skip_binary '($skip.name)' matched ($matches | length) executables; expected exactly one" }
        }
    }
}

# Run one test binary under Darling in its own session (setsid), output to files, and kill the
# whole process group on timeout. A plain `timeout` only signals `darling`: its mldr children
# keep the output pipe open and `complete` then waits for them forever (seen: a 24 minute hang).
export def run_one [abs: string, skips: list<string>, threads: int, secs: int, --launcher: string = "darling"]: nothing -> record {
    let out = (mktemp -t darling-out-XXXXXX)
    let err = (mktemp -t darling-err-XXXXXX)
    let script = r#'out=$1; err=$2; secs=$3; shift 3
# own session + process group (pgid == pid) so one kill reaches darling and its mldr children
if command -v setsid >/dev/null 2>&1; then
  setsid "$@" </dev/null >"$out" 2>"$err" &
else
  perl -e 'use POSIX; setsid(); exec @ARGV' -- "$@" </dev/null >"$out" 2>"$err" &
fi
pid=$!
n=0
while kill -0 $pid 2>/dev/null; do
  if [ $n -ge $secs ]; then
    kill -KILL -- -$pid 2>/dev/null
    pkill -KILL -s $pid 2>/dev/null
    echo 124; exit 0
  fi
  sleep 1; n=$((n+1))
done
wait $pid; echo $?'#
    let code = (^bash -c $script bash $out $err ($secs | into string) $launcher $abs --test-threads ($threads | into string) ...$skips | str trim | into int)
    let r = { exit_code: $code, stdout: (open --raw $out), stderr: (open --raw $err) }
    rm -f $out $err
    $r
}

def "main run" [...exe: string, --allow-fail, --skip-file: path = "scripts/ci/darling_skip.toml", --test-threads: int = 1, --attempts: int = 3, --timeout-secs: int = 120] {
    if ($exe | is-empty) {
        error make --unspanned { msg: "no test executables supplied" }
    }
    if $attempts < 1 or $timeout_secs < 1 or $test_threads < 1 {
        error make --unspanned { msg: "attempts, timeout-secs and test-threads must all be positive" }
    }
    let skips = skip_args $skip_file
    validate_binary_skips $exe $skip_file
    mut results = []
    for e in $exe {
        if (binary_skipped $e $skip_file) {
            print $"⏭ ($e) skipped, see scripts/ci/darling_skip.toml"
            continue
        }
        let abs = $e | path expand
        print $"▶ ($e)"
        # Darling flakes now and then (a binary exits 1 before main, with no output). A real
        # failure fails every attempt; a flake passes on retry and is logged, not hidden.
        mut r = { exit_code: 1, stdout: "", stderr: "" }
        mut attempt = 0
        while $r.exit_code != 0 and $attempt < $attempts {
            $attempt += 1
            # timeout: a hung darling must not stall the job (124 = timed out)
            $r = (run_one $abs $skips $test_threads $timeout_secs)
            print $"  attempt ($attempt)/($attempts): exit ($r.exit_code)"
            if $r.exit_code != 0 {
                print -e $"── ($e) attempt ($attempt) ──"
                print -e $r.stdout
                print -e $r.stderr
            } else {
                print $r.stdout
                if ($r.stderr | str trim | is-not-empty) { print -e $r.stderr }
            }
        }
        if $r.exit_code == 0 and $attempt > 1 {
            print $"::warning::($e) needed ($attempt) attempts under Darling"
        }
        $results = $results | append { exe: $e, code: $r.exit_code }
    }
    print ($results | each {|r| { exe: $r.exe, code: $r.code, result: (if $r.code == 0 { "pass" } else { "fail" }) } })
    let s = summarize $results
    print $"passed: ($s.passed), failed: ($s.failed)"
    if $s.failed > 0 and not $allow_fail { exit 1 }
}

def main [] { print "nu scripts/ci/darling_tests.nu install | build | run <exe>..." }
