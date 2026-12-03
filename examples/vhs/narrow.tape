# VHS tape: narrow
# A narrow terminal (~65 columns): the pie and the secondary columns make room, the currency stays in the header, and the hints shrink to the keys that matter.
#
# Runs on the throw-away data from fixture.nu with HOME and the config dir
# redirected into /tmp, so it never reads your real logs or settings.

Output examples/vhs/generated/narrow.gif

Set Shell "bash"
Set FontSize 14
Set Width 640
Set Height 760
Set PlaybackSpeed 1.0
Set Theme "Catppuccin Mocha"

Hide
Type 'cargo build -p tokenburn-tui 2>/dev/null && nu examples/vhs/fixture.nu && echo DONE-$((6*7))'
Enter
Wait+Screen@300s /DONE-42/
Type 'eval "$(nu examples/vhs/fixture.nu env)" && clear'
Enter
Type "target/debug/tokenburn-tui --all --daily --theme 'Tokyo Night'"
Enter
Sleep 3s
Show

Sleep 2s
Down
Down
Down
Sleep 1s
# The projects view and back: the table keeps only what fits
Type "p"
Sleep 2.5s
Type "p"
Sleep 1.5s
# The pickers fit too
Type "C"
Sleep 800ms
Down
Sleep 600ms
Down
Sleep 600ms
Down
Sleep 1.2s
Escape
Sleep 1s
Type "T"
Sleep 1s
Down
Sleep 600ms
Down
Sleep 1.2s
Escape
Sleep 1s
Type "q"
Sleep 500ms
