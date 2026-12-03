# Flathub submission

Everything for the first submission to `flathub/flathub`. Do it once; after that
`scripts/ci/update_flathub.nu` (the release workflow) keeps the app repo current.

## Order

1. Cut the release: `just release X.Y.Z`. The tag must exist, because the manifest and the
   metainfo screenshots point at `vX.Y.Z`.
2. Fork `flathub/flathub`, branch off `new-pr`, add a folder named after the app id with:
   - `io.github.sorinirimies.TokenBurn.yml` (this directory's manifest, with the real commit:
     `git rev-parse vX.Y.Z^{commit}`)
   - `cargo-sources.json` (`python3 flatpak-cargo-generator.py Cargo.lock -o cargo-sources.json`,
     from `flatpak-builder-tools/cargo`)
3. Open the PR against `new-pr` with the text below.
4. After it is accepted, Flathub creates `flathub/io.github.sorinirimies.TokenBurn`; give the
   release workflow push access via the `FLATHUB_TOKEN` secret.

## PR text

> Add io.github.sorinirimies.TokenBurn
>
> TokenBurn is written in Rust (iced). It reads the local logs of AI coding tools (pi, Claude
> Code, Codex, Zed, ...) and shows how many tokens were used and what they cost, by day, tool
> and project.
>
> A few things you may want to ask about:
>
> - `--filesystem=home:ro`: the logs live in hidden folders spread over the home folder
>   (`~/.pi`, `~/.claude`, `~/.codex`, `~/.local/share/zed`, ...). It only reads them.
> - No network access: it never talks to the internet.
>
> I am the upstream author. It builds offline from `cargo-sources.json`.

## Not verified here

Written on macOS, where `flatpak-builder` does not run: the Flatpak has never been built. Build it once on Linux
before opening the PR, and check that the Zed and OpenCode logs under `~/.local/share` are found (the sandbox
redirects `XDG_DATA_HOME`):

    flatpak-builder --user --install --force-clean build packaging/flatpak/io.github.sorinirimies.TokenBurn.yml
