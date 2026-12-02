//! Windows: embed the app icon into `tokenburn-web.exe`, so Explorer and shortcuts show it.
//! Other targets need nothing here.

fn main() -> std::io::Result<()> {
    println!("cargo:rerun-if-changed=assets/tokenburn.ico");
    #[cfg(windows)]
    if std::env::var("CARGO_CFG_TARGET_OS").as_deref() == Ok("windows") {
        winresource::WindowsResource::new()
            .set_icon("assets/tokenburn.ico")
            .compile()?;
    }
    Ok(())
}
