use std/assert
use ../ci/darling_tests.nu [test_executables summarize skip_args binary_skipped validate_binary_skips package_scope map_paths run_one]
use runner.nu run-tests

def artifact [exe: any, test: bool] {
    { reason: "compiler-artifact", profile: { test: $test }, executable: $exe } | to json -r
}

def "test darling tests: keeps only test artifacts with an executable" [] {
    let lines = [
        (artifact "/t/a" true)
        (artifact "/t/b" false)
        (artifact null true)
    ]
    assert equal (test_executables $lines) ["/t/a"]
}

def "test darling tests: ignores non-json and other reasons" [] {
    let other = { reason: "build-finished", success: true } | to json -r
    let lines = ["not json at all" $other (artifact "/t/a" true) ""]
    assert equal (test_executables $lines) ["/t/a"]
}

def "test darling tests: dedupes and sorts" [] {
    let lines = [
        (artifact "/t/c" true)
        (artifact "/t/a" true)
        (artifact "/t/c" true)
        (artifact "/t/b" true)
    ]
    assert equal (test_executables $lines) ["/t/a" "/t/b" "/t/c"]
}

def "test darling tests: empty input gives no executables" [] {
    assert equal (test_executables []) []
}

def "test darling tests: default scope is headless packages only" [] {
    assert equal (package_scope []) [-p tokenburn-core -p tokenburn -p tokenburn-tui -p tokenburn-web]
    assert equal (package_scope [tokenburn-core tokenburn-tui]) [-p tokenburn-core -p tokenburn-tui]
}

def "test darling tests: map paths preserve the workspace parent" [] {
    assert equal (map_paths "/home/runner" "/home/runner/work/repo/repo") {
        link: "/home/runner/.darling/home/runner/work/repo"
        target: "/Volumes/SystemRoot/home/runner/work/repo"
    }
    assert error { map_paths "/home/runner" "/repo" }
    assert error { map_paths "/home/runner" "relative/repo" }
}

def "test darling tests: empty executable file fails and writes results" [] {
    let d = mktemp -d
    "" | save -f ($d | path join executables.txt)
    let script = $env.FILE_PWD | path join ../ci/darling_tests.nu
    let r = (^nu $script run-from-files --dir $d | complete)
    assert ($r.exit_code != 0)
    assert ((open --raw ($d | path join results.log)) | str contains "no test executables supplied")
    rm -rf $d
}

def "test darling tests: build artifacts and failures are recorded" [] {
    let d = mktemp -d
    let fake = ($d | path join cargo)
    '#!/bin/sh
if [ "$FAKE_FAIL" = 1 ]; then echo fake-build-error >&2; exit 7; fi
echo '{"reason":"compiler-artifact","profile":{"test":true},"executable":"/tmp/foo"}'
' | save -f $fake
    chmod +x $fake
    let script = $env.FILE_PWD | path join ../ci/darling_tests.nu
    let ok = (with-env { PATH: ([$d] | append $env.PATH), FAKE_FAIL: "0" } { ^nu $script build-to-files --dir $d | complete })
    assert equal $ok.exit_code 0
    assert equal ((open --raw ($d | path join executables.txt)) | str trim) "/tmp/foo"
    let bad = (with-env { PATH: ([$d] | append $env.PATH), FAKE_FAIL: "1" } { ^nu $script build-to-files --dir $d | complete })
    assert ($bad.exit_code != 0)
    assert ((open --raw ($d | path join build-errors.log)) | str contains "fake-build-error")
    rm -rf $d
}

def "test darling tests: run from file reports a failed executable" [] {
    let d = mktemp -d
    let fake = ($d | path join darling)
    "#!/bin/sh\necho fake-darling-failure >&2\nexit 3\n" | save -f $fake
    chmod +x $fake
    "/tmp/some-test-1234567890abcdef\n" | save -f ($d | path join executables.txt)
    let script = $env.FILE_PWD | path join ../ci/darling_tests.nu
    let r = (with-env { PATH: ([$d] | append $env.PATH) } { ^nu $script run-from-files --dir $d | complete })
    assert ($r.exit_code != 0)
    assert ((open --raw ($d | path join results.log)) | str contains "fake-darling-failure")
    rm -rf $d
}

def "test darling tests: summarize counts passed and failed" [] {
    let results = [{ code: 0 } { code: 1 } { code: 0 } { code: 101 }]
    let s = summarize $results
    assert equal $s.passed 2
    assert equal $s.failed 2
}

def "test darling tests: summarize of nothing is zeros" [] {
    let s = summarize []
    assert equal $s.passed 0
    assert equal $s.failed 0
}

def "test darling tests: skip_args turns the skip file into libtest flags" [] {
    let f = (mktemp -t darling-skip-XXXX.toml)
    "[[skip]]\ntest = \"a\"\nwhy = \"x\"\n[[skip]]\ntest = \"b\"\nwhy = \"y\"\n" | save -f $f
    assert equal (skip_args $f) ["--skip" "a" "--skip" "b"]
    rm $f
}

def "test darling tests: skip_args of a missing file is empty" [] {
    assert equal (skip_args /nonexistent/skip.toml) []
}

def "test darling tests: the shipped skip file names every test with a reason" [] {
    let file = (open ($env.FILE_PWD | path join ../ci/darling_skip.toml))
    let skips = $file.skip? | default []
    let binary_skips = $file.skip_binary? | default []
    assert ($skips | all {|s| ($s.test | str length) > 0 and ($s.why | str length) > 0 })
    assert ($binary_skips | all {|s| ($s.name | str length) > 0 and ($s.why | str length) > 0 })
}

def "test darling tests: binary_skipped matches artifact name, ignoring the hash" [] {
    let f = (mktemp -t darling-skip-XXXX.toml)
    "[[skip_binary]]\nname = \"watch\"\nwhy = \"x\"\n" | save -f $f
    let base = "/w/target/x86_64-apple-darwin/debug/deps"
    assert (binary_skipped $"($base)/watch-b2ee8a125fc648f9" $f)
    assert (not (binary_skipped $"($base)/cli-aaaaaaaaaaaaaaaa" $f))
    assert (not (binary_skipped $"($base)/watch-1003ad04a650ae24" /nonexistent/skip.toml))
    rm $f
}

def "test darling tests: binary skip must match exactly one artifact" [] {
    let f = (mktemp -t darling-skip-XXXX.toml)
    "[[skip_binary]]\nname = \"watch\"\nwhy = \"x\"\n" | save -f $f
    let base = "/w/target/x86_64-apple-darwin/debug/deps"
    let watch = $"($base)/watch-b2ee8a125fc648f9"
    validate_binary_skips [$watch] $f
    assert error { validate_binary_skips [] $f }
    assert error { validate_binary_skips [$watch $"($base)/watch-aaaaaaaaaaaaaaaa"] $f }
    rm $f
}

def "test darling tests: empty executable list cannot pass" [] {
    let script = $env.FILE_PWD | path join ../ci/darling_tests.nu
    let result = (^nu $script run | complete)
    assert ($result.exit_code != 0)
    assert ($result.stderr | str contains "no test executables supplied")
}

# A fake `darling`: a launcher that spawns a child outliving it and holding the output pipe.
def fake_launcher [] {
    let f = (mktemp -t fake-darling-XXXX)
    "#!/bin/sh\ncase \"$1\" in hang) (sleep 300 &); sleep 300 ;; ok) echo fine; exit 0 ;; bad) echo boom >&2; exit 3 ;; esac\n" | save -f $f
    chmod +x $f
    $f
}

def "test darling tests: run_one returns the exit code and output" [] {
    let l = fake_launcher
    let ok = run_one ok [] 1 5 --launcher $l
    assert equal $ok.exit_code 0
    assert ($ok.stdout | str contains "fine")
    let bad = run_one bad [] 1 5 --launcher $l
    assert equal $bad.exit_code 3
    assert ($bad.stderr | str contains "boom")
    rm $l
}

def "test darling tests: run_one kills a hung launcher and its children, no 24 minute hang" [] {
    let l = fake_launcher
    let t = date now
    let r = run_one hang [] 1 2 --launcher $l
    assert equal $r.exit_code 124
    assert (((date now) - $t) < 20sec)
    rm $l
}

def main [] { run-tests }
