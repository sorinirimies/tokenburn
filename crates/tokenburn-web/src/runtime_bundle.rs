//! The Topcoat browser runtime, built into the binary.
//!
//! Live mode needs Topcoat's browser script (`topcoat asset bundle`), which the framework only
//! serves from a directory. It is small, so `runtime/topcoat.js` is committed, compiled into the
//! binary and unpacked into the user's cache folder on first start. One file is all that has to
//! be installed: `cargo install`, a package or a copied `.exe` all run live.
//!
//! Asset ids depend on the build machine's source paths, so the manifest is written at run time
//! from the id this very binary expects ([`topcoat::runtime::SCRIPT`]).
//! `scripts/ci/check_runtime.nu` checks that the committed script is the one the pinned Topcoat
//! version bundles.

use std::{
    fs, io,
    path::{Path, PathBuf},
};

use topcoat::asset::AssetBundle;

/// The runtime script, as `topcoat asset bundle` writes it.
pub const SCRIPT_JS: &[u8] = include_bytes!("../runtime/topcoat.js");

/// FNV-1a, 64 bit: names the unpacked file after its content (cache busting, like Topcoat does).
fn content_hash(bytes: &[u8]) -> u64 {
    bytes.iter().fold(0xcbf2_9ce4_8422_2325, |h, b| {
        (h ^ u64::from(*b)).wrapping_mul(0x0100_0000_01b3)
    })
}

/// The `manifest.toml` for a script with this `id`, saved as `file`.
pub fn manifest(id: u64, file: &str, hash: u64) -> String {
    format!(
        "version = 1\n\n[[assets]]\nid = {id}\nfile = \"{file}\"\nhash = \"{hash:016x}\"\ncontent_type = \"text/javascript\"\n"
    )
}

/// Where the runtime is unpacked: `<cache>/tokenburn-web/runtime-<id>-<hash>`.
pub fn cache_dir(env: impl Fn(&str) -> Option<std::ffi::OsString>, id: u64, hash: u64) -> PathBuf {
    let base = if cfg!(windows) {
        env("LOCALAPPDATA").map(PathBuf::from)
    } else if cfg!(target_os = "macos") {
        env("HOME").map(|h| PathBuf::from(h).join("Library/Caches"))
    } else {
        env("XDG_CACHE_HOME")
            .filter(|v| !v.is_empty())
            .map(PathBuf::from)
            .or_else(|| env("HOME").map(|h| PathBuf::from(h).join(".cache")))
    };
    base.unwrap_or_else(std::env::temp_dir)
        .join("tokenburn-web")
        .join(format!("runtime-{id:x}-{hash:016x}"))
}

/// Write the script and its manifest into `dir` unless they are already there.
pub fn unpack(dir: &Path, id: u64, js: &[u8]) -> io::Result<()> {
    let hash = content_hash(js);
    let file = format!("topcoat-{hash:016x}.js");
    if dir.join("manifest.toml").is_file() && dir.join(&file).is_file() {
        return Ok(());
    }
    fs::create_dir_all(dir)?;
    // The manifest goes last: a half-written directory is not mistaken for a bundle.
    fs::write(dir.join(&file), js)?;
    fs::write(dir.join("manifest.toml"), manifest(id, &file, hash))
}

/// Unpack the built-in runtime and load it.
pub fn load() -> io::Result<AssetBundle> {
    let id = topcoat::runtime::SCRIPT.id().as_u64();
    let dir = cache_dir(|k| std::env::var_os(k), id, content_hash(SCRIPT_JS));
    unpack(&dir, id, SCRIPT_JS)?;
    AssetBundle::load_dir(dir)
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn the_runtime_is_the_browser_script() {
        assert!(SCRIPT_JS.len() > 10_000);
    }

    #[test]
    fn the_manifest_names_the_id_and_the_file() {
        let m = manifest(42, "topcoat-x.js", 7);
        assert!(m.contains("id = 42\n") && m.contains("file = \"topcoat-x.js\""));
        assert!(m.contains("content_type = \"text/javascript\""));
    }

    #[test]
    fn unpacked_runtime_loads_and_knows_its_script() {
        let dir = std::env::temp_dir().join(format!("tb-rt-{}", std::process::id()));
        let _ = fs::remove_dir_all(&dir);
        let id = topcoat::runtime::SCRIPT.id();
        unpack(&dir, id.as_u64(), SCRIPT_JS).unwrap();
        unpack(&dir, id.as_u64(), SCRIPT_JS).unwrap(); // second start: nothing to do
        let bundle = AssetBundle::load_dir(&dir).unwrap();
        let asset = bundle.get(id).expect("the runtime script is in the bundle");
        assert!(asset.name().starts_with("topcoat-") && asset.name().ends_with(".js"));
        assert_eq!(fs::read(dir.join(asset.name())).unwrap(), SCRIPT_JS);
        let _ = fs::remove_dir_all(&dir);
    }

    #[test]
    fn the_cache_folder_follows_the_platform() {
        let none = |_: &str| None;
        let d = cache_dir(none, 1, 2);
        assert!(d.starts_with(std::env::temp_dir()));
        let home = |k: &str| (k == "HOME").then(|| "/h".into());
        let d = cache_dir(home, 1, 2);
        if cfg!(target_os = "macos") {
            assert!(d.starts_with("/h/Library/Caches/tokenburn-web"));
        } else if cfg!(not(windows)) {
            assert!(d.starts_with("/h/.cache/tokenburn-web"));
        }
    }
}
