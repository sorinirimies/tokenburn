# tokenburn-core

UI-agnostic core of [TokenBurn](https://github.com/sorinirimies/tokenburn):
collectors for the local logs of **pi**, **Zed**, **Claude Code**, **Codex**,
**Copilot CLI**, **Gemini CLI**, **OpenCode** and **Amp**, plus the
aggregation logic shared by the CLI (`tokenburn`), TUI (`tokenburn-tui`) and
GUI (`tokenburn-gui`).

No network access — everything is read from local files.

## Notifications feature

The default `notifications` feature sends desktop spending-limit alerts via
`notify-rust`. For headless builds without a macOS SDK (such as Darling CI),
`--no-default-features` removes that dependency. `notify_alerts` then sends
nothing and returns zero; limit calculation and shared alert-log writes still
occur, so do not run such a build against a real user's alert log if a normal
front-end should send those alerts later. The CLI, TUI, GUI and web packages
forward this feature by default.

## Themes and settings

`features/theme/` holds the 43 shared palettes (`AppTheme`: background, surface, border, selection,
three text colours, accent/success/warning/error and eight **series** colours — one per tool);
`features/settings/` stores the chosen theme in `settings.json`. Front-ends convert `Rgb` to their own
colour type (ratatui `Color::Rgb`, iced `Color`, CSS custom properties) and never hard-code colours.

## Adding a tool

1. Add a variant to `Tool` (`features/usage/types.rs`) — `ALL`, `as_str`, `display_name`.
2. Add `features/<tool>/{mod,ops}.rs` with `collect_<tool>(start) -> Result<Vec<Row>>`, a pure
   `roots()` / `resolve_roots()` (so tests can feed fake environments), and fixture tests.
3. Register it in the `jobs` array in `lib.rs` (`collect`) and in `ToolFilter::ALL`.

Rules every collector follows: honour the tool's own env override, treat a missing directory as
"no rows", skip malformed lines, split cached tokens out of `input` when the tool counts them
inside it, and de-duplicate when the tool logs a message more than once.
