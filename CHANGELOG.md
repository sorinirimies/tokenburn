# Changelog

All notable changes to this project are documented here. It is generated from
[Conventional Commits](https://www.conventionalcommits.org) by
[git-cliff](https://git-cliff.org) — do not edit it by hand.

## [0.4.7](https://github.com/sorinirimies/tokenburn/compare/v0.4.6...v0.4.7) — 2026-12-14

### 📚 Documentation

- Install from the arch-repo pacman repository (bash, zsh, Nushell) ([`9acbb94`](https://github.com/sorinirimies/tokenburn/commit/9acbb94a375dc7881718730c6e3336adae159826))

### 📦 Dependencies

- Nightly cargo update 2026-12-14 ([`dc262b4`](https://github.com/sorinirimies/tokenburn/commit/dc262b4ff55b7247038747ef3316b9257d5d13d7))
- Nightly cargo update 2026-12-12 ([`8540920`](https://github.com/sorinirimies/tokenburn/commit/8540920158ab4318d8c00375bf2783acaf5edfd3))
- Nightly cargo update 2026-12-11 ([`62e50e4`](https://github.com/sorinirimies/tokenburn/commit/62e50e4be475afd241661678776e9d8b2634a277))

## [0.4.6](https://github.com/sorinirimies/tokenburn/compare/v0.4.5...v0.4.6) — 2026-12-10

### ✨ Features

- **web:** Build the Topcoat browser runtime into tokenburn-web ([`acbfdbf`](https://github.com/sorinirimies/tokenburn/commit/acbfdbf6aa6f9aefecece68b8b93251933d6fbc9))
- New app icon (a token ring with a flame through its rim), embedded in all four binaries, shown in README, GUI and web ([`f908d62`](https://github.com/sorinirimies/tokenburn/commit/f908d62fe4ab216e14ebfebe49180aad5600bb4e))

### 🐛 Bug fixes

- **nix:** Link zstd and sqlite ([`63980a4`](https://github.com/sorinirimies/tokenburn/commit/63980a499c468ea01cdad7a00e3cd4618aacc0fa))

### 📦 Dependencies

- Upgrade dependencies 2026-12-10 ([`ff58d2f`](https://github.com/sorinirimies/tokenburn/commit/ff58d2f3fb729962adc2a42cd201aeedefb913ea))
- Nightly cargo update 2026-12-05 ([`e0741c0`](https://github.com/sorinirimies/tokenburn/commit/e0741c0f06d621282ec4cbbbba6aad2ba79a01a5))
- Nightly cargo update 2026-12-04 ([`5a6b030`](https://github.com/sorinirimies/tokenburn/commit/5a6b0301c4a25331159a50a3fd3789ace7028637))
- Nightly cargo update 2026-12-02 ([`8bc104f`](https://github.com/sorinirimies/tokenburn/commit/8bc104f8ced68b92a14335498e5ea11ad218da66))
- Nightly cargo update 2026-12-01 ([`9c9518d`](https://github.com/sorinirimies/tokenburn/commit/9c9518dea19af83e956ff64c2d0b0cdf02ed6024))
- Nightly cargo update 2026-11-30 ([`f2d070d`](https://github.com/sorinirimies/tokenburn/commit/f2d070dc931f22b891104e57d700e0273d74587c))
- Nightly cargo update 2026-11-29 ([`81c1b59`](https://github.com/sorinirimies/tokenburn/commit/81c1b592152c1cff31bab83c0509564a818e8042))
- Nightly cargo update 2026-11-28 ([`6a2607e`](https://github.com/sorinirimies/tokenburn/commit/6a2607e43cd4cdb97f84d0cf5148ea1c3a1a9c63))
- Nightly cargo update 2026-11-27 ([`989aee1`](https://github.com/sorinirimies/tokenburn/commit/989aee1cfd2c533e7c98e468e8add49a2d07f3b6))

### 🔄 CI and release

- Exempt the Codeberg mirror from the parity test ([`7d70aa3`](https://github.com/sorinirimies/tokenburn/commit/7d70aa3a73511146c81d5d94d42eeb612106705a))
- Fix workflow parity tests for the Codeberg mirror; deps: serde_json 1.0.157 ([`19b4307`](https://github.com/sorinirimies/tokenburn/commit/19b4307517448a2a53d7d76d0b7d5645ea796f89))
- Skip the Git LFS pre-push check when mirroring to Codeberg ([`8313de6`](https://github.com/sorinirimies/tokenburn/commit/8313de6670160bf7bc950a1ff175520205fc4e2b))
- Mirror the default branch and tags to Codeberg ([`ab225c7`](https://github.com/sorinirimies/tokenburn/commit/ab225c7c64eb317cee640c291d5af9b1d56acd14))
- Run macOS nightly in macos.yml, not on every push ([`9ba7cea`](https://github.com/sorinirimies/tokenburn/commit/9ba7cea716af74279b458bb8d77e3922f6f2ac72))
- **packaging:** Publish like gitkraft and cleansys - Homebrew, Scoop, winget, AUR (+bin), Snap, Flathub, apt repo, COPR, OBS, Nix ([`269411d`](https://github.com/sorinirimies/tokenburn/commit/269411d878beb2f18c7d60c5d6d94d7cce464c3a))

## [0.4.5](https://github.com/sorinirimies/tokenburn/compare/v0.4.4...v0.4.5) — 2026-11-26

### 📦 Dependencies

- Nightly cargo update 2026-11-26 ([`73274e9`](https://github.com/sorinirimies/tokenburn/commit/73274e9a3d418cc6868994ba7113562b1a36fe11))

## [0.4.4](https://github.com/sorinirimies/tokenburn/compare/v0.4.3...v0.4.4) — 2026-11-26

### 📦 Dependencies

- Nightly cargo update 2026-11-24 ([`1fc37be`](https://github.com/sorinirimies/tokenburn/commit/1fc37be787e46d698ea7aa50254ba9055232ecb7))
- Nightly cargo update 2026-11-24 ([`13d37ff`](https://github.com/sorinirimies/tokenburn/commit/13d37ffdaca729376691f74af6a3625363b1d1ee))
- Update cookie/url/rustix for RUSTSEC-2026-0594, -0592, -0486 ([`e9e9ee3`](https://github.com/sorinirimies/tokenburn/commit/e9e9ee39ccff1d016735d3d93314f12ca7ede816))

### 🔄 CI and release

- **deps-update:** Delete deps.tar after extracting so bump_version sees a clean tree ([`cf60b54`](https://github.com/sorinirimies/tokenburn/commit/cf60b5455057ff4e4dc66b298c930d9ea6babdf7))
- Move the nightly failure notice into scripts/ci/notify_failure.nu ([`328aabc`](https://github.com/sorinirimies/tokenburn/commit/328aabc9ce7ac2c05b2c72820b6235c71da68740))
- Open an issue when the nightly fails; fix header comment ([`e177fe9`](https://github.com/sorinirimies/tokenburn/commit/e177fe98da92e960c9911e86af73a2038c026aea))

## [0.4.2](https://github.com/sorinirimies/tokenburn/compare/v0.4.1...v0.4.2) — 2026-11-20

### ✨ Features

- **core:** Estimate the cost of Zed threads from model prices ([`a5755d9`](https://github.com/sorinirimies/tokenburn/commit/a5755d9ccb9b312d679c6cef924cfccb098f51e1))

## [0.4.1](https://github.com/sorinirimies/tokenburn/compare/v0.3.15...v0.4.1) — 2026-11-19

### ✨ Features

- Savings detail by source, type and origin (core, CLI --savings-detail, GUI Savings view) ([`fb49714`](https://github.com/sorinirimies/tokenburn/commit/fb49714c0e692100f1bfc11bec8a42b9066d6749))

### 🐛 Bug fixes

- **gui:** Keep loading spinner in a fixed-size header slot so the header never reflows ([`56f8fe2`](https://github.com/sorinirimies/tokenburn/commit/56f8fe2f85ff94d274099cae93f07dcc95876c7f))
- **deny:** Ignore RUSTSEC-2026-0543 (chrono unmaintained), drop stale pin-utils ignore ([`16964a0`](https://github.com/sorinirimies/tokenburn/commit/16964a0a3a7144030a7a07bab4846fbf890521b9))
- **gui:** Never squeeze the Settings/About menu; drop-downs fill the rest and wrap ([`a1113ee`](https://github.com/sorinirimies/tokenburn/commit/a1113ee1cc8f18d5831a0ba6b0051c80ff8f0c0e))
- **ci:** Pin topcoat-cli to 0.10.0 to match the topcoat runtime ([`8de4857`](https://github.com/sorinirimies/tokenburn/commit/8de4857352067d5644d232e02310dc4853f1e515))

### 📦 Dependencies

- Nightly cargo update 2026-11-18 ([`9fa4919`](https://github.com/sorinirimies/tokenburn/commit/9fa4919031ca6e97134926f54c6e337b917be2c7))
- Nightly cargo update 2026-11-18 ([`238f34e`](https://github.com/sorinirimies/tokenburn/commit/238f34e8497ba943e75ca1b069e61d5c38de2a58))
- Nightly cargo update 2026-11-17 ([`6381c80`](https://github.com/sorinirimies/tokenburn/commit/6381c80e54fa74fa3e1a09115dbff5ced306e9b4))
- Nightly cargo update 2026-11-16 ([`2ca5658`](https://github.com/sorinirimies/tokenburn/commit/2ca56580707f83f163530740e4d4a9cdcbb7b45a))
- Nightly cargo update 2026-11-14 ([`f837ca0`](https://github.com/sorinirimies/tokenburn/commit/f837ca04feb580b7538cad73e78e305439ce79b7))
- Nightly cargo update 2026-11-13 ([`b5d74ba`](https://github.com/sorinirimies/tokenburn/commit/b5d74ba5d86336d25f86145baae2860271cd973b))

## [0.3.15](https://github.com/sorinirimies/tokenburn/compare/v0.3.14...v0.3.15) — 2026-11-12

### 📦 Dependencies

- Bump rusqlite to 0.42 (libsqlite3-sys 0.40, RUSTSEC-2026-0459) ([`3305e8a`](https://github.com/sorinirimies/tokenburn/commit/3305e8a86cdfab666a2ed1bc200b15fbeeb7f866))
- Nightly cargo update 2026-11-11 ([`61e7874`](https://github.com/sorinirimies/tokenburn/commit/61e787440ebbfd5abd66e309832beb449cc92e12))

## [0.3.14](https://github.com/sorinirimies/tokenburn/compare/v0.3.13...v0.3.14) — 2026-11-10

### ♻️ Refactor

- Drop the unused tracing dependency and dead_code allows the build doesn't need; gate on unused dependencies ([`45cc8c4`](https://github.com/sorinirimies/tokenburn/commit/45cc8c44e5601592779c40162d60a889a0f7d432))

### 📦 Dependencies

- Bump tui-nuances to 0.1.11 ([`39cd583`](https://github.com/sorinirimies/tokenburn/commit/39cd5834c223637c966edc8bf08ceb37813cfcbf))
- Nightly cargo update 2026-11-10 ([`422ffd6`](https://github.com/sorinirimies/tokenburn/commit/422ffd65532bab2ae403d959b6e09e417b6d726a))
- Nightly cargo update 2026-11-09 ([`3acd2f7`](https://github.com/sorinirimies/tokenburn/commit/3acd2f7c8e398f55d3bf5b77b48cc3754357b4e0))
- Nightly cargo update 2026-11-07 ([`0a93b15`](https://github.com/sorinirimies/tokenburn/commit/0a93b156190d21748edf90b9d58bdd9d3e1f4b34))
- Nightly cargo update 2026-11-06 ([`b27a8b1`](https://github.com/sorinirimies/tokenburn/commit/b27a8b1972535eb4a9eecce4ae63498d53a7ef85))
- Nightly cargo update 2026-11-05 ([`ccd59d3`](https://github.com/sorinirimies/tokenburn/commit/ccd59d3ca71286673bdf64c15ea4012ee92c28cd))
- Nightly cargo update 2026-11-04 ([`b008e28`](https://github.com/sorinirimies/tokenburn/commit/b008e2856bd4192fe9abd6a227740145b1ade032))
- Nightly cargo update 2026-11-03 ([`76cfc61`](https://github.com/sorinirimies/tokenburn/commit/76cfc61db5f4dfc850949fdb55f942714cee4e2b))

### 🔄 CI and release

- Download archives to a file so curl retries a dropped transfer, instead of piping into tar ([`fa291fd`](https://github.com/sorinirimies/tokenburn/commit/fa291fd6fa02de430ad4e5ce97e7648342b88388))
- **release:** Queue release runs instead of cancelling one mid-publish ([`894d549`](https://github.com/sorinirimies/tokenburn/commit/894d5496b0d6007f212efaa61a30cd8c90d46c05))
- Scan the git history for secrets with gitleaks ([`7d22635`](https://github.com/sorinirimies/tokenburn/commit/7d22635559e3d5c2ea1193fffaf93894f38d9fac))

### 🔧 Chores

- **deny:** List pin-utils (RUSTSEC-2026-0441) in deny.toml; no upgrade path ([`9805db8`](https://github.com/sorinirimies/tokenburn/commit/9805db84dbb5ea7a9e0171da2b7e567bc6d37a7c))

## [0.3.13](https://github.com/sorinirimies/tokenburn/compare/v0.3.12...v0.3.13) — 2026-11-02

### ✨ Features

- **core:** Count pi-squeeze's savings log as a pi savings source ([`5ea0f7c`](https://github.com/sorinirimies/tokenburn/commit/5ea0f7cba2a91ca17dd3f864714a0a53dfc9344a))
- **core:** Count pi-context-diet's savings log as a pi savings source ([`a8e65b5`](https://github.com/sorinirimies/tokenburn/commit/a8e65b5e2862faa690db376a14de133386b35277))

## [0.3.12](https://github.com/sorinirimies/tokenburn/compare/v0.3.11...v0.3.12) — 2026-11-02

### ⚡ Performance

- **core:** Parse amp, cline, gemini, copilot and opencode files in parallel ([`a3716eb`](https://github.com/sorinirimies/tokenburn/commit/a3716eb9c17bc2d4ab134fcf5cbea25b64fb1512))
- **core:** Parse session files in parallel; test(tui): menu survives every wide width; chore: dev profile, document dead_code allow ([`7d04d10`](https://github.com/sorinirimies/tokenburn/commit/7d04d10192aecad132d19ba22498bcbcc3275703))

### 📚 Documentation

- README explains the parallel cold start ([`ca305f3`](https://github.com/sorinirimies/tokenburn/commit/ca305f3df021d6c64c929cbe593a955d69448079))

## [0.3.11](https://github.com/sorinirimies/tokenburn/compare/v0.3.7...v0.3.11) — 2026-11-02

### 🐛 Bug fixes

- **tui:** Reserve room for the labelled menu so long titles shed chips first ([`cedc82e`](https://github.com/sorinirimies/tokenburn/commit/cedc82e7cddd60e49e8b983e51013b9adb4af88b))
- **tui:** Make the header responsive so the menu and chips never clip ([`d12a39a`](https://github.com/sorinirimies/tokenburn/commit/d12a39a789546d58087c50a872df104c710e2256))

### 📚 Documentation

- Drop the per-repo agent rules skill; the shared skills cover it ([`b96e820`](https://github.com/sorinirimies/tokenburn/commit/b96e82045b4b9660769b0b03b9607f8de1194b7d))
- This repo's agent rules as a project skill in .agents/skills ([`ad27827`](https://github.com/sorinirimies/tokenburn/commit/ad27827271bf9822ea722bf3eebc2ee83204b5a8))
- Move agent rules from .zed/rules.md to AGENTS.md ([`c60e01a`](https://github.com/sorinirimies/tokenburn/commit/c60e01a8af6a8bcd46f5f040631e44f53e3a6bda))

### 📦 Dependencies

- Nightly cargo update 2026-11-02 ([`57f6d80`](https://github.com/sorinirimies/tokenburn/commit/57f6d80411ad8a914b9157c6ce7d86f80d9d064c))

### 🔄 CI and release

- **fuzz:** Fall back to an older nightly when the latest cannot build ([`dbe4913`](https://github.com/sorinirimies/tokenburn/commit/dbe4913bda9ff47647129b6e7ddd4560799dda3c))

### 🔧 Chores

- Remove AGENTS.md ([`b82065d`](https://github.com/sorinirimies/tokenburn/commit/b82065df0d932d045b5e5356c8d1bb99c8e3d5e2))

## [0.3.7](https://github.com/sorinirimies/tokenburn/compare/v0.3.6...v0.3.7) — 2026-10-31

### ✨ Features

- **tui:** Take theme colours from tui-nuances ([`f81cdbc`](https://github.com/sorinirimies/tokenburn/commit/f81cdbcf1590c01e129431967cb8fa7346ffa2b3))

### 📦 Dependencies

- Bump tokio and zstd to patch RUSTSEC advisories ([`4e55941`](https://github.com/sorinirimies/tokenburn/commit/4e55941cae1cd22fa66731391dc31ee04e76c955))
- Bump tui-nuances to 0.1.10 ([`ac80a81`](https://github.com/sorinirimies/tokenburn/commit/ac80a814a21d907a410f4cf0354bc03c5861bb6b))

### 🔄 CI and release

- Nightly merges lockfile-only updates; bump + release only when a Cargo.toml requirement changes ([`32f189f`](https://github.com/sorinirimies/tokenburn/commit/32f189fa14417c940d5fa8134b09da013ceda18e))
- Nightly dependency update merges Cargo.lock only, no version bump or release ([`acd6cee`](https://github.com/sorinirimies/tokenburn/commit/acd6cee4bf9b16e7d2f82352b95d5ed5f9bce031))

## [0.3.6](https://github.com/sorinirimies/tokenburn/compare/v0.3.5...v0.3.6) — 2026-10-20

### 📦 Dependencies

- Nightly cargo update 2026-10-20 ([`39bfa71`](https://github.com/sorinirimies/tokenburn/commit/39bfa71fc1e8e5747fd2f00e10ed99605b67e859))

## [0.3.5](https://github.com/sorinirimies/tokenburn/compare/v0.3.4...v0.3.5) — 2026-10-19

### 🔄 CI and release

- Retry rustup install on transient network failures ([`1d8f0b4`](https://github.com/sorinirimies/tokenburn/commit/1d8f0b467185f14219c0d773324477fbdc378713))

## [0.3.4](https://github.com/sorinirimies/tokenburn/compare/v0.3.3...v0.3.4) — 2026-10-19

### ✨ Features

- Caption the drop-downs; clearer web labels; update lockfile ([`ad119f0`](https://github.com/sorinirimies/tokenburn/commit/ad119f01447ca7efbdc4f1b7b0fe9b737bca240c))

### 🐛 Bug fixes

- **scripts:** Bump_version rejects versions equal to or older than the current one ([`87512c1`](https://github.com/sorinirimies/tokenburn/commit/87512c173013460b7ff812c48588f73daead162c))

### 🔄 CI and release

- Ignore unmaintained zbus stack advisories in cargo-deny ([`d993a60`](https://github.com/sorinirimies/tokenburn/commit/d993a60a7b03bb02b8dc2b841d1cb18c13fdcf96))

### 💄 Style

- Move button styles above test module (clippy) ([`a3ca74c`](https://github.com/sorinirimies/tokenburn/commit/a3ca74cbf18c0207cbd07c5ef9d020efb3f35582))
- Highlight action buttons in GUI and web ([`1730d2c`](https://github.com/sorinirimies/tokenburn/commit/1730d2cf5b3060a907d8bf72e2a0b3ece5ed6c31))

## [0.3.3](https://github.com/sorinirimies/tokenburn/compare/v0.3.2...v0.3.3) — 2026-10-18

### 📦 Dependencies

- Nightly cargo update 2026-10-18 ([`e09a30f`](https://github.com/sorinirimies/tokenburn/commit/e09a30fdd02e43576d1f94b7d6cdf14298aaa492))

## [0.3.2](https://github.com/sorinirimies/tokenburn/compare/v0.3.1...v0.3.2) — 2026-10-18

### ✨ Features

- Spending limits with desktop alerts; cost is always the last card/column ([`91d8c4a`](https://github.com/sorinirimies/tokenburn/commit/91d8c4aa6e13187eb563711364e1653cca00c60b))

## [0.3.1](https://github.com/sorinirimies/tokenburn/compare/v0.3.0...v0.3.1) — 2026-10-17

### 📦 Dependencies

- Nightly cargo update 2026-10-17 ([`ccbd6ed`](https://github.com/sorinirimies/tokenburn/commit/ccbd6edcf14216548bcf09f8118574d0ddf67022))

## [0.3.0](https://github.com/sorinirimies/tokenburn/compare/v0.2.7...v0.3.0) — 2026-10-17

### ✨ Features

- Show savings (prompt cache, rtk, pi compaction) in CLI, TUI, GUI and web ([`e87a01a`](https://github.com/sorinirimies/tokenburn/commit/e87a01a3e4975be5c085fac95ef9e296b0d9f729))

## [0.2.6](https://github.com/sorinirimies/tokenburn/compare/v0.2.5...v0.2.6) — 2026-10-16

### ✨ Features

- Add Cline, Roo Code, Kilo Code and Qwen Code providers; update README ([`37b5ef3`](https://github.com/sorinirimies/tokenburn/commit/37b5ef3ab4bc468da93f0c066705b65238389531))

### 🖥️ Front-ends

- Serve Cyberpunk CSS via /cyberpunk.css (inline style was HTML-escaped); fix flaky theme tests ([`1359fa8`](https://github.com/sorinirimies/tokenburn/commit/1359fa836a6745de502469e1c0126df50f714551))
- Exit on last page close and on Ctrl+C/SIGTERM ([`90b4414`](https://github.com/sorinirimies/tokenburn/commit/90b441481bfadf71e0c5e7ac86a40ee8ea22f521))

## [0.2.5](https://github.com/sorinirimies/tokenburn/compare/v0.2.4...v0.2.5) — 2026-10-15

### 📦 Dependencies

- Nightly cargo update 2026-10-15 ([`f32006e`](https://github.com/sorinirimies/tokenburn/commit/f32006e9da9229ce2c1b4aaadab7b36afa7f567c))

### 🔄 CI and release

- Prebuilt Nushell, cargo-deny + cargo-audit security workflow ([`f76633a`](https://github.com/sorinirimies/tokenburn/commit/f76633a843b59cbcb4b2989013bb8ed695677e0c))
- Prebuilt Nushell, cargo-deny + cargo-audit security workflow ([`fafcd35`](https://github.com/sorinirimies/tokenburn/commit/fafcd356fefac3525e5486b57859530c2c568825))

### 🔧 Chores

- **justfile:** Push/pull current branch instead of hardcoded main ([`ca8fca9`](https://github.com/sorinirimies/tokenburn/commit/ca8fca922eb3da06d5ee290cca6b2f919e4a2581))
- **justfile:** Skip unconfigured remotes in *-all recipes ([`cd1b706`](https://github.com/sorinirimies/tokenburn/commit/cd1b706cae06f3436d530e404cc116e285023f42))

## [0.2.4](https://github.com/sorinirimies/tokenburn/compare/v0.2.3...v0.2.4) — 2026-10-14

### 📦 Dependencies

- Nightly cargo update 2026-10-14 ([`7af4caa`](https://github.com/sorinirimies/tokenburn/commit/7af4caae79615c7d0f3d34d7a0db7ed711cc5620))

### 🔄 CI and release

- Split fuzz into own workflow; add audit & fuzz badges to README ([`972b2e9`](https://github.com/sorinirimies/tokenburn/commit/972b2e9ccce12e1191df27f9003e58686da09734))
- Add cargo-fuzz targets + fuzz smoke job; fix audit/fuzz findings ([`d858477`](https://github.com/sorinirimies/tokenburn/commit/d85847748ac2b1618d0fc33d485e2e48329e9225))
- Download rustup script before running ([`f1474bb`](https://github.com/sorinirimies/tokenburn/commit/f1474bbe90adc052875f772704eec77760510d19))

## [0.2.3](https://github.com/sorinirimies/tokenburn/compare/v0.2.2...v0.2.3) — 2026-10-13

### 📦 Dependencies

- Nightly cargo update 2026-10-13 ([`26a68cc`](https://github.com/sorinirimies/tokenburn/commit/26a68cc0117d076d58eceee606962386da8ff898))

## [0.2.2](https://github.com/sorinirimies/tokenburn/compare/v0.2.1...v0.2.2) — 2026-10-12

### ✨ Features

- Version label in titles, About and Settings tabs, theme selector last ([`078ac56`](https://github.com/sorinirimies/tokenburn/commit/078ac56e4224536f450d75ec60bd6f86bee8f700))

### 🔄 CI and release

- **security:** Add cargo-audit workflow and just audit recipe ([`07dae40`](https://github.com/sorinirimies/tokenburn/commit/07dae400eb86018b0126bb8504a3692c814dae8b))

## [0.2.1](https://github.com/sorinirimies/tokenburn/compare/v0.2.0...v0.2.1) — 2026-10-09

### 🐛 Bug fixes

- **gui:** Unresolved rustdoc link to macos ([`fcd841f`](https://github.com/sorinirimies/tokenburn/commit/fcd841f45dcd6833e569cc05edaef67039bc099e))

## [0.2.0](https://github.com/sorinirimies/tokenburn/compare/v0.1.9...v0.2.0) — 2026-10-09

### 🐛 Bug fixes

- **gui:** Add the macOS Window menu so Zoom, Move & Resize and the tiling shortcuts work ([`4f66056`](https://github.com/sorinirimies/tokenburn/commit/4f660565ed5aca8b7d7f09cdab708bbbaef06c67))

### ♻️ Refactor

- **gui:** Move the macOS window menu into a window module (window::setup) ([`f83ab3b`](https://github.com/sorinirimies/tokenburn/commit/f83ab3b8c94c52d9a67ebb226115002ae39babb4))

## [0.1.9](https://github.com/sorinirimies/tokenburn/compare/v0.1.8...v0.1.9) — 2026-10-07

### ⚡ Performance

- Lower memory — borrow rows instead of copying them (drill, TUI), stream huge Zed threads; add soak tests ([`7fee2a2`](https://github.com/sorinirimies/tokenburn/commit/7fee2a220747fc0732d55c2d543336cdd1923289))

### 🔄 CI and release

- **gitea:** Retry rustup and cargo downloads (a network timeout failed a run) ([`4fb3b20`](https://github.com/sorinirimies/tokenburn/commit/4fb3b206296e76ff19499321290d688f88f46c10))
- Release only for real upgrades; never for downgrades, checksum-only or dev-only changes ([`f7f0516`](https://github.com/sorinirimies/tokenburn/commit/f7f0516e0c8e2f5b5bf9c77e5e64a09ef2d5178e))

## [0.1.8](https://github.com/sorinirimies/tokenburn/compare/v0.1.7...v0.1.8) — 2026-10-07

### 📦 Dependencies

- Nightly cargo update 2026-10-07 ([`9fcec07`](https://github.com/sorinirimies/tokenburn/commit/9fcec07125e212e136c333989fc45d6c13002aa4))

## [0.1.7](https://github.com/sorinirimies/tokenburn/compare/v0.1.6...v0.1.7) — 2026-10-06

### 🔄 CI and release

- **release:** Prune old Gitea release files with nushell; no python in the release pipeline ([`b071dc8`](https://github.com/sorinirimies/tokenburn/commit/b071dc81bd2292838e40481773ffba257e8066f6))
- **release:** Keep only the latest release's files on Gitea (prune older assets) ([`10ca942`](https://github.com/sorinirimies/tokenburn/commit/10ca94230b0489f51bb3037ab10783b34adcb199))

### 🔧 Chores

- Ignore __pycache__ ([`9ff506c`](https://github.com/sorinirimies/tokenburn/commit/9ff506c8027a946a0b525e739cb6619b00f086de))

## [0.1.6](https://github.com/sorinirimies/tokenburn/compare/v0.1.5...v0.1.6) — 2026-10-06

### 📚 Documentation

- Prebuilt downloads are on GitHub only (Gitea is a private mirror) ([`0358907`](https://github.com/sorinirimies/tokenburn/commit/0358907142167321d70144f8ba8a394ace59aab2))

## [0.1.5](https://github.com/sorinirimies/tokenburn/compare/v0.1.4...v0.1.5) — 2026-10-06

### ✨ Features

- Responsive TUI, GUI and web on shared wide/medium/narrow breakpoints ([`22345d9`](https://github.com/sorinirimies/tokenburn/commit/22345d9e3ecadb136d3e901d43708544ca0d233f))
- Currency selector in the CLI, TUI, GUI and web (41 currencies incl. RON, RUB; costs in cents; user-set rates in settings.json) ([`eb972ca`](https://github.com/sorinirimies/tokenburn/commit/eb972ca7dc7ffd21d9283cbb80f7649325894203))
- Show costs with one decimal; share all number formatting in core::utils::fmt ([`7e4af5f`](https://github.com/sorinirimies/tokenburn/commit/7e4af5f49ebc9d25490af689c0af4e5b0b9d72a7))

### 📚 Documentation

- Say cross-platform up front; drop the platform support section ([`f3fc678`](https://github.com/sorinirimies/tokenburn/commit/f3fc678b7fcf3cce4d78e65f01ed74b64add288b))

## [0.1.4](https://github.com/sorinirimies/tokenburn/compare/v0.1.3...v0.1.4) — 2026-10-06

### 📚 Documentation

- Changelog covers front-end and release commits and dependency updates; commit conventions ([`13e071e`](https://github.com/sorinirimies/tokenburn/commit/13e071ec7d0fc9818f5c63dc404cca41a8aa728d))
- Install badges for the TUI, GUI and web crates ([`830e909`](https://github.com/sorinirimies/tokenburn/commit/830e909c46767e8354dc914e8ae7855ef4faef40))
- Rewrite the README around the TUI, GUI and web front-ends; drop the performance section ([`07cb429`](https://github.com/sorinirimies/tokenburn/commit/07cb4293480800869062ced4c866a7dc848d6b8f))

### 🔄 CI and release

- **release:** Install the aarch64 libc headers on Gitea (apt skipped them under --no-install-recommends) ([`b20e460`](https://github.com/sorinirimies/tokenburn/commit/b20e460fc963763025a37265b0645cd311eae930))

## [0.1.3](https://github.com/sorinirimies/tokenburn/releases/tag/v0.1.3) — 2026-10-06

### ✨ Features

- Clickable, interactive, animated charts in the GUI and web (drill-down by bar/slice); no manual refresh anywhere ([`8c7f141`](https://github.com/sorinirimies/tokenburn/commit/8c7f141fdc0c40e817bc66872cb90de13401b4d3))
- TUI row filters and auto-update on every front-end ([`8bdfacb`](https://github.com/sorinirimies/tokenburn/commit/8bdfacb95667d621c812f54f9ff5cfd499d0f58b))
- 43 shared colour themes for the TUI, GUI and web dashboard ([`77eaf3a`](https://github.com/sorinirimies/tokenburn/commit/77eaf3a60b777d8cbd2356c567edae87e9f1d0bc))
- Collect usage from Claude Code, Codex, Copilot CLI, Gemini CLI, OpenCode and Amp ([`f17c193`](https://github.com/sorinirimies/tokenburn/commit/f17c193a9c8f33a1fbd54e4f6e5ab8720228517d))
- **tui:** Use tui-spinner, tui-piechart, tui-checkbox, tui-slider; release tooling for 0.1.0 ([`051685d`](https://github.com/sorinirimies/tokenburn/commit/051685dd6d1b62ef836f1db147404049270ba09e))
- Cross-platform release packaging, X11+Wayland GUI, per-OS log paths, web runtime bundling ([`644adec`](https://github.com/sorinirimies/tokenburn/commit/644adec47af16ae9529e9800cd3ee1152480f1cf))
- Tokenburn workspace — core, clap CLI, Ratatui TUI, Iced GUI and Topcoat web dashboard ([`5c1c7fc`](https://github.com/sorinirimies/tokenburn/commit/5c1c7fc900be6077c9c29c24fb325fb35f19b432))

### 🐛 Bug fixes

- **ci:** Nightly dependency update — install nu via setup-nu (install-action has no 'nushell' tool) ([`b34d214`](https://github.com/sorinirimies/tokenburn/commit/b34d2144777c6b4ddcd9fca442bc505e7f4f2581))
- **ci:** Set MSRV to 1.90 (the Linux dependency graph needs it: ordered-float 5.5, uuid 1.27) ([`605c4f7`](https://github.com/sorinirimies/tokenburn/commit/605c4f7eb6866bd9154122296da817d19af8b800))
- **tui:** Satisfy clippy field_reassign_with_default in options tests ([`5f93f63`](https://github.com/sorinirimies/tokenburn/commit/5f93f6321c2a06caa78851a018d4e8e416072023))

### ⚡ Performance

- Per-file parse caches + dirty-only TUI redraw; feat: charts in GUI and web; test: web e2e, CLI e2e, view tests ([`0616e6a`](https://github.com/sorinirimies/tokenburn/commit/0616e6a6f73e93a02d5ee42c9fc7e4a08972b4ac))

### 🖥️ Front-ends

- Remove the manual refresh key (r / F5); everything self-updates ([`ecb1b33`](https://github.com/sorinirimies/tokenburn/commit/ecb1b334b7e6dc965f0d0cd5d9fbb434d6f15716))
- Remove the Refresh button (everything auto-updates); refresh GUI screenshots ([`96756f2`](https://github.com/sorinirimies/tokenburn/commit/96756f202eaa8b2b3f8b56f1a2997406f83b3c2b))

### 📚 Documentation

- Rules for demo assets ([`f364319`](https://github.com/sorinirimies/tokenburn/commit/f3643199dfa24193ed2522ee081e39d4e6f98663))
- VHS tapes + GUI/web screenshots (git LFS), README charts/perf, just bench/coverage/screenshots ([`571e524`](https://github.com/sorinirimies/tokenburn/commit/571e524ea7a59ee60f7cd8a73d9f3a6da0a4e9e5))

### 📦 Build

- Slim debug profile (line tables only) so target/ stays small ([`bae86f7`](https://github.com/sorinirimies/tokenburn/commit/bae86f7c06aedb18538efcff6c896b7a449380cd))

### 🔄 CI and release

- Run the quality gate first; bump, changelog, commit and tag only once it is green, with rollback ([`2908f9a`](https://github.com/sorinirimies/tokenburn/commit/2908f9a773006b0f73ae3aa4a624ed965824bf13))
- Release only when something that ships changed (ignore dev/test-only lockfile churn) ([`560ee0f`](https://github.com/sorinirimies/tokenburn/commit/560ee0fbdb2a40d9621d2c424a91be20cbda7fcb))
- Drop the Linux GUI -dev apt packages (nothing links them) and retry apt ([`6575b50`](https://github.com/sorinirimies/tokenburn/commit/6575b508840ee92f8ba40c3ef7478d7f267aef0c))
- Independent fully-automatic nightly dependency updates on GitHub and Gitea (no mirroring) ([`27a232b`](https://github.com/sorinirimies/tokenburn/commit/27a232b5aafde71d925d1211de1e524ae092c856))


