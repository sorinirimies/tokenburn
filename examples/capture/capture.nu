#!/usr/bin/env nu
# Regenerate every GUI / web screenshot and the GIFs built from them.
# (The terminal GIFs come from `just vhs-all`; VHS cannot record a GUI or a browser.)
#
#   nu examples/capture/capture.nu all                    everything (GUI half: macOS only, or SKIP_GUI=1)
#   nu examples/capture/capture.nu gif <out.gif> <secs> <png>...   stitch screenshots into a looping GIF
#   nu examples/capture/capture.nu gui <out-dir> [theme...]        the GUI, one window per theme
#   nu examples/capture/capture.nu gui-responsive <out-dir>        the GUI at the three layout classes
#
# Needs a debug build of tokenburn-gui and tokenburn-web, ffmpeg, node >= 22 and a
# Chromium-based browser (BROWSER=/path/to/it to override). The GUI half needs macOS and a
# free desktop (it brings the window to the front).

use ../vhs/fixture.nu demo-env

const THEMES = ["Tokyo Night" "Catppuccin Mocha" "Solarized Light" "Dracula"]

def root []: nothing -> string { $env.FILE_PWD | path join .. .. | path expand }

# "Tokyo Night" -> tokyo-night
export def slug [theme: string]: nothing -> string {
    $theme | str lowercase | str replace --all " " "-" | str replace --all --regex '[^a-z0-9-]' ""
}

# Stitch screenshots into a looping GIF (ffmpeg, two-pass palette for clean colours).
def "main gif" [out: string, secs: float, ...frames: string] {
    let tmp = mktemp --directory
    $frames | enumerate | each {|f| cp $f.item ($tmp | path join $"($f.index + 1 | fill --width 3 --character '0' --alignment right).png") } | ignore
    let width = $env.GIF_WIDTH? | default 1100
    ^ffmpeg -loglevel error -y -framerate (1 / $secs) -i ($tmp | path join "%03d.png") -vf $"scale=($width):-1:flags=lanczos,split[a][b];[a]palettegen=stats_mode=diff[p];[b][p]paletteuse=dither=bayer:bayer_scale=4" -loop 0 $out
    rm -rf $tmp
    print $"wrote ($out)"
}

# The unix id's window rectangle "x y w h" (macOS, System Events).
def window-rect [pid: int]: nothing -> list<string> {
    ^osascript -e $"tell application \"System Events\" to tell \(first process whose unix id is ($pid)\) to get {position, size} of window 1"
        | str replace --all "," "" | split row " " | where {|s| $s != "" } | each {|s| $s | str trim }
}

def shoot [pid: int, file: string, settle: duration] {
    do { ^osascript -e $"tell application \"System Events\" to set frontmost of \(first process whose unix id is ($pid)\) to true" } | complete | ignore
    sleep $settle
    let r = window-rect $pid
    ^screencapture -x -R $"($r.0),($r.1),($r.2),($r.3)" $file
}

# Screenshots of the desktop GUI, one window per theme.
def "main gui" [out: string, ...themes: string] {
    if $nu.os-info.name != "macos" { error make {msg: "capture gui needs macOS (screencapture)"} }
    let themes = if ($themes | is-empty) { ["Default"] } else { $themes }
    mkdir $out
    ^nu ((root) | path join examples vhs fixture.nu)
    with-env (demo-env) {
        for theme in $themes {
            let pid = (job-spawn-gui ["--daily" "--all" "--theme" $theme] {})
            sleep 5sec
            let file = ($out | path join $"gui-(slug $theme).png")
            shoot $pid $file 1sec
            ^kill $pid
            print $"wrote ($file)"
        }
    }
}

# Start the GUI in the background, return its pid.
def job-spawn-gui [args: list<string>, extra: record]: nothing -> int {
    let gui = (root) | path join target debug tokenburn-gui
    with-env $extra {
        ^sh -c $"'($gui)' ($args | each {|a| $"'($a)'" } | str join ' ') >/dev/null 2>&1 & echo $!" | str trim | into int
    }
}

# Screenshots of the desktop GUI at the three layout classes.
def "main gui-responsive" [out: string] {
    if $nu.os-info.name != "macos" { error make {msg: "capture gui-responsive needs macOS (screencapture)"} }
    mkdir $out
    ^nu ((root) | path join examples vhs fixture.nu)
    with-env (demo-env) {
        for entry in [[name size]; [wide "1200x760"] [medium "800x800"] [narrow "400x820"]] {
            let pid = (job-spawn-gui ["--daily" "--all" "--theme" "Tokyo Night"] {TOKENBURN_GUI_SIZE: $entry.size})
            sleep 6sec
            let file = ($out | path join $"gui-($entry.name).png")
            shoot $pid $file 1.5sec
            ^kill $pid
            print $"wrote ($file)"
        }
    }
}

def default-browser []: nothing -> string {
    if $nu.os-info.name == "macos" { return "/Applications/Brave Browser.app/Contents/MacOS/Brave Browser" }
    ["chromium" "google-chrome" "brave-browser"] | each {|b| which $b | get -o 0.path } | compact | get -o 0 | default ""
}

def "main all" [] {
    let root = root
    let gen = $root | path join examples vhs generated
    let shots = mktemp --directory
    mkdir $gen
    let me = $env.CURRENT_FILE

    if $nu.os-info.name == "macos" and ($env.SKIP_GUI? | is-empty) {
        ^nu $me gui $shots ...$THEMES
        cp ($shots | path join "gui-tokyo-night.png") ($gen | path join gui.png)
        ^nu $me gif ($gen | path join gui.gif) 1.8 ...($THEMES | each {|t| $shots | path join $"gui-(slug $t).png" })
    } else {
        print "skipping the GUI (macOS only, or SKIP_GUI is set)"
    }

    ^nu ($root | path join examples vhs fixture.nu)
    let browser = $env.BROWSER? | default (default-browser)
    if not ($browser | path exists) { error make {msg: "no Chromium-based browser found; set BROWSER=/path/to/it"} }

    let port = 3971
    let debug = 9335
    let prof = mktemp --directory
    with-env (demo-env) {
        let web = ^sh -c $"'($root)/target/debug/tokenburn-web' --port ($port) --no-open >/dev/null 2>&1 & echo $!" | str trim
        let chrome = ^sh -c $"'($browser)' --headless=new --no-first-run --remote-debugging-port=($debug) --user-data-dir='($prof)' about:blank >/dev/null 2>&1 & echo $!" | str trim
        sleep 8sec
        let res = try {
            with-env {DEBUG_PORT: ($debug | into string)} {
                ^node ($root | path join examples capture web.mjs) $port $shots ...$THEMES
                # The interactive session: hover/click a bar, a slice and a legend row, then clear.
                ^node ($root | path join examples capture web_interactive.mjs) $port ($shots | path join interactive)
            }
            null
        } catch {|e| $e }
        ^kill $web $chrome
        if $res != null { rm -rf $prof $shots; error make {msg: $res.msg} }
    }
    ^nu $me gif ($gen | path join web-interactive.gif) 0.7 ...(glob ($shots | path join interactive "step-*.png") | sort)
    cp ($shots | path join "web-tokyo-night.png") ($gen | path join web.png)
    ^nu $me gif ($gen | path join web.gif) 1.8 ...($THEMES | each {|t| $shots | path join $"web-(slug $t).png" })
    rm -rf $prof $shots
}

def main [] { print "usage: nu examples/capture/capture.nu <all|gif|gui|gui-responsive>" }
