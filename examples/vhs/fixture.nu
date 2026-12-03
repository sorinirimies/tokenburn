#!/usr/bin/env nu
# Builds the throw-away data the TokenBurn demos (VHS tapes, screenshots) run on, so no real
# session log ever ends up in a recording.
#
#   nu examples/vhs/fixture.nu            create /tmp/tokenburn-demo-home (35 days of logs for
#                                         all eight tools), the same numbers every day
#   nu examples/vhs/fixture.nu append     add one fresh pi turn "now" (live-refresh demo)
#   nu examples/vhs/fixture.nu env        print the environment the demos run with, as
#                                         `export` lines:  eval "$(nu examples/vhs/fixture.nu env)"

const HOME_DIR = "/tmp/tokenburn-demo-home"
const DAYS = 35

# The environment the demos run with.
export def demo-env []: nothing -> record {
    {
        HOME: $HOME_DIR
        TOKENBURN_CONFIG_DIR: $"($HOME_DIR)/.config/tokenburn"
        TOKENBURN_ZED_DB: $"($HOME_DIR)/zed/threads.db"
        XDG_DATA_HOME: $"($HOME_DIR)/.local/share"
    }
}

# A repeatable pseudo-random integer in lo..=hi: the same key always gives the same number.
export def rnd [key: string, lo: int, hi: int]: nothing -> int {
    let h = ($"20260506-($key)" | hash md5 | str substring 0..7 | $"0x($in)" | into int)
    $lo + ($h mod ($hi - $lo + 1))
}

# A repeatable fraction in 0..1.
export def frac [key: string]: nothing -> float { (rnd $key 0 999999) / 1000000.0 }

# Busier on weekdays, a gentle upward trend, the odd quiet day.
export def day-weight [day: datetime, ago: int]: nothing -> float {
    let base = if ($day | format date "%u" | into int) >= 6 { 0.25 } else { 1.0 }
    let trend = 0.6 + 0.8 * (($DAYS - $ago) / $DAYS)
    let luck = [0.2 0.7 1.0 1.0 1.2 1.6] | get (rnd $"luck-($ago)" 0 5)
    $base * $trend * $luck
}

# `n` sorted moments of the working day, none in the future.
export def moments [day: datetime, n: int, key: string]: nothing -> list<datetime> {
    let now = date now
    let start = ($day | format date "%Y-%m-%d" | $in + " 08:00:00 +0000" | into datetime)
    if $n <= 0 { return [] }
    0..<$n
        | each {|i| $start + ((rnd $"($key)-t($i)" 0 600) * 1min) }
        | where {|t| $t <= $now }
        | sort
}

export def iso [t: datetime]: nothing -> string { $t | format date "%Y-%m-%dT%H:%M:%S.000Z" }

def save-lines [path: string, lines: list<string>] {
    if ($lines | is-empty) { return }
    mkdir ($path | path dirname)
    $lines | str join "\n" | $in + "\n" | save --force $path
}

def day-list []: nothing -> list<record<ago: int, day: datetime, name: string>> {
    let today = (date now | format date "%Y-%m-%d" | into datetime)
    0..<$DAYS | each {|i|
        let ago = $DAYS - 1 - $i
        let day = $today - ($ago * 1day)
        {ago: $ago, day: $day, name: ($day | format date "%Y-%m-%d")}
    }
}

def make-pi [root: string, days: list<any>] {
    let projects = [[name share]; [atlas 0.5] [orbit 0.3] [nova 0.2]]
    for d in $days {
        for p in $projects {
            let n = (40 * (day-weight $d.day $d.ago) * $p.share | math round | into int)
            let lines = moments $d.day $n $"pi-($d.name)-($p.name)" | enumerate | each {|m|
                let k = $"pi-($d.name)-($p.name)-($m.index)"
                let out = rnd $"($k)o" 300 3200
                let cr = rnd $"($k)r" 30000 220000
                let cw = rnd $"($k)w" 0 14000
                let inp = rnd $"($k)i" 2 30
                let cost = ($cr * 3e-7 + $out * 1.5e-5 + $cw * 3.75e-6 + $inp * 3e-6) | math round --precision 4
                {timestamp: (iso $m.item), message: {role: assistant, usage: {input: $inp, output: $out, cacheRead: $cr, cacheWrite: $cw, cost: {total: $cost}}}} | to json --raw
            }
            save-lines $"($root)/.pi/agent/sessions/--Users-demo-Projects-($p.name)--/($d.name)_($p.name).jsonl" $lines
        }
    }
}

def make-claude [root: string, days: list<any>] {
    for d in $days {
        let n = (22 * (day-weight $d.day $d.ago) | math round | into int)
        let lines = moments $d.day $n $"cc-($d.name)" | enumerate | each {|m|
            let k = $"cc-($d.name)-($m.index)"
            {timestamp: (iso $m.item), requestId: $"req-($d.name)-($m.index)", sessionId: $d.name, message: {id: $"msg-($d.name)-($m.index)", model: "claude-sonnet", usage: {
                input_tokens: (rnd $"($k)i" 2 40), output_tokens: (rnd $"($k)o" 200 2600),
                cache_creation_input_tokens: (rnd $"($k)w" 0 12000), cache_read_input_tokens: (rnd $"($k)r" 20000 180000)}}} | to json --raw
        }
        save-lines $"($root)/.claude/projects/-Users-demo-Projects-atlas/($d.name).jsonl" $lines
    }
}

# Codex logs cumulative totals.
def make-codex [root: string, days: list<any>] {
    for d in $days {
        if ($d.day | format date "%u" | into int) >= 6 and (frac $"cx-skip-($d.name)") < 0.7 { continue }
        let n = (14 * (day-weight $d.day $d.ago) | math round | into int)
        let meta = {timestamp: (iso ($d.day + 9hr)), type: session_meta, payload: {cwd: "/Users/demo/Projects/orbit"}} | to json --raw
        let steps = moments $d.day $n $"cx-($d.name)" | enumerate | each {|m|
            let k = $"cx-($d.name)-($m.index)"
            let di = rnd $"($k)i" 8000 60000
            {t: $m.item, i: $di, c: ($di * (0.3 + 0.5 * (frac $"($k)c")) | into int), o: (rnd $"($k)o" 150 1800)}
        }
        let lines = $steps | reduce --fold {tot: {i: 0, c: 0, o: 0}, out: []} {|s, acc|
            let tot = {i: ($acc.tot.i + $s.i), c: ($acc.tot.c + $s.c), o: ($acc.tot.o + $s.o)}
            {tot: $tot, out: ($acc.out | append ({timestamp: (iso $s.t), type: event_msg, payload: {type: token_count, info: {total_token_usage: {input_tokens: $tot.i, cached_input_tokens: $tot.c, output_tokens: $tot.o}}}} | to json --raw))}
        } | get out
        if ($lines | is-not-empty) {
            let y = $d.day | format date "%Y"
            let m = $d.day | format date "%m"
            let dd = $d.day | format date "%d"
            save-lines $"($root)/.codex/sessions/($y)/($m)/($dd)/rollout-($d.name).jsonl" ([$meta] ++ $lines)
        }
    }
}

# One shutdown event per Copilot CLI session.
def make-copilot [root: string, days: list<any>] {
    let now = date now
    for d in $days {
        if (frac $"cp-skip-($d.name)") < 0.45 { continue }
        let t = $d.day + 15hr
        if $t > $now { continue }
        let k = $"cp-($d.name)"
        let ev = {type: "session.shutdown", timestamp: (iso $t), data: {modelMetrics: {"gpt-5-mini": {usage: {inputTokens: (rnd $"($k)i" 60000 400000), outputTokens: (rnd $"($k)o" 2000 20000), cacheReadTokens: (rnd $"($k)r" 10000 120000), cacheWriteTokens: 0}}}}} | to json --raw
        save-lines $"($root)/.copilot/session-state/($d.name).jsonl" [$ev]
    }
}

def make-gemini [root: string, days: list<any>] {
    for d in $days {
        if (frac $"gm-skip-($d.name)") < 0.5 { continue }
        let msgs = moments $d.day (rnd $"gm-n-($d.name)" 3 12) $"gm-($d.name)" | enumerate | each {|m|
            let k = $"gm-($d.name)-($m.index)"
            let inp = rnd $"($k)i" 8000 90000
            {type: gemini, timestamp: (iso $m.item), model: "gemini-2.5-pro", tokens: {input: $inp, output: (rnd $"($k)o" 200 2400), cached: ($inp * (0.6 * (frac $"($k)c")) | into int), thoughts: (rnd $"($k)t" 0 1500), tool: 0}}
        }
        if ($msgs | is-not-empty) {
            let path = $"($root)/.gemini/tmp/a1b2c3/chats/session-($d.name).json"
            mkdir ($path | path dirname)
            {sessionId: $d.name, startTime: (iso ($d.day + 10hr)), messages: $msgs} | to json --raw | save --force $path
        }
    }
}

def make-opencode [root: string, days: list<any>] {
    let db = $"($root)/.local/share/opencode/opencode.db"
    mkdir ($db | path dirname)
    let rows = $days | each {|d|
        moments $d.day (18 * (day-weight $d.day $d.ago) | math round | into int) $"oc-($d.name)" | enumerate | each {|m|
            let k = $"oc-($d.name)-($m.index)"
            let ms = (($m.item | into int) / 1000000 | into int)
            let data = {role: assistant, modelID: "claude-sonnet", providerID: anthropic, time: {created: $ms}, path: {cwd: "/Users/demo/Projects/nova"}, cost: (0.01 + 0.34 * (frac $"($k)$")) , tokens: {input: (rnd $"($k)i" 2 60), output: (rnd $"($k)o" 200 2400), reasoning: (rnd $"($k)e" 0 600), cache: {read: (rnd $"($k)r" 10000 120000), write: (rnd $"($k)w" 0 9000)}}} | to json --raw
            {id: $"m($d.name)-($m.index)", session_id: $"s($d.name)", time_created: $ms, data: $data}
        }
    } | flatten
    $rows | into sqlite $db --table-name message
}

def make-amp [root: string, days: list<any>] {
    for d in $days {
        if (frac $"amp-skip-($d.name)") < 0.55 { continue }
        let msgs = moments $d.day (rnd $"amp-n-($d.name)" 2 9) $"amp-($d.name)" | enumerate | each {|m|
            let k = $"amp-($d.name)-($m.index)"
            {role: assistant, usage: {model: "amp-smart", timestamp: (iso $m.item), inputTokens: (rnd $"($k)i" 1000 30000), outputTokens: (rnd $"($k)o" 100 1500), cacheCreationInputTokens: (rnd $"($k)w" 0 5000), cacheReadInputTokens: (rnd $"($k)r" 5000 60000)}}
        }
        if ($msgs | is-not-empty) {
            let path = $"($root)/.local/share/amp/threads/T-($d.name).json"
            mkdir ($path | path dirname)
            {messages: $msgs} | to json --raw | save --force $path
        }
    }
}

# Zed keeps zstd-compressed JSON threads in sqlite (plain JSON when zstd is missing).
def make-zed [root: string, days: list<any>] {
    let have_zstd = (which zstd | is-not-empty)
    let rows = $days | each {|d|
        moments $d.day (rnd $"zd-n-($d.name)" 0 3) $"zd-($d.name)" | enumerate | each {|m|
            let k = $"zd-($d.name)-($m.index)"
            let doc = {model: {model: "claude-sonnet-4"}, cumulative_token_usage: {input_tokens: (rnd $"($k)i" 5000 80000), output_tokens: (rnd $"($k)o" 500 9000)}} | to json --raw
            let blob = if $have_zstd { $doc | ^zstd -q -c | into binary } else { $doc | into binary }
            {id: $"z-($d.name)-($m.index)", summary: demo, updated_at: (iso $m.item), data_type: (if $have_zstd { "zstd" } else { "json" }), data: $blob, created_at: (iso $m.item)}
        }
    } | flatten
    if ($rows | is-not-empty) { $rows | into sqlite $"($root)/zed/threads.db" --table-name threads }
}

# One fresh pi turn "now".
def append-turn [] {
    let latest = glob $"($HOME_DIR)/.pi/agent/sessions/*/*.jsonl" | each {|f| {f: $f, m: (ls $f | get 0.modified)} } | sort-by m | last | get f
    let k = (date now | format date "%s%f")
    let out = rnd $"($k)o" 400 2400
    let cr = rnd $"($k)r" 40000 160000
    let cw = rnd $"($k)w" 0 9000
    let inp = rnd $"($k)i" 2 12
    let cost = ($cr * 3e-7 + $out * 1.5e-5 + $cw * 3.75e-6) | math round --precision 4
    {timestamp: (iso (date now | date to-timezone UTC)), message: {role: assistant, usage: {input: $inp, output: $out, cacheRead: $cr, cacheWrite: $cw, cost: {total: $cost}}}}
        | to json --raw | $in + "\n" | save --append $latest
}

def main [verb?: string] {
    match $verb {
        "env" => { demo-env | items {|k, v| print $"export ($k)=($v)" } | ignore }
        "append" => { append-turn }
        null => {
            rm -rf $HOME_DIR
            mkdir $"($HOME_DIR)/.config/tokenburn" $"($HOME_DIR)/zed"
            let days = day-list
            make-pi $HOME_DIR $days
            make-claude $HOME_DIR $days
            make-codex $HOME_DIR $days
            make-copilot $HOME_DIR $days
            make-gemini $HOME_DIR $days
            make-opencode $HOME_DIR $days
            make-amp $HOME_DIR $days
            make-zed $HOME_DIR $days
            print $"demo home: ($HOME_DIR)"
        }
        _ => { error make {msg: $"unknown verb ($verb): env | append"} }
    }
}
