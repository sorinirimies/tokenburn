# TokenBurn for Nix: the CLI, TUI, GUI and web binaries from one workspace build.
# The flake at the repository root builds it from the checkout; a nixpkgs copy
# would swap `src` for fetchFromGitHub and `cargoLock` for `cargoHash`.
{
  lib,
  stdenv,
  rustPlatform,
  pkg-config,
  perl,
  sqlite,
  zstd,
  zlib,
  fontconfig,
  libxkbcommon,
  wayland,
  vulkan-loader,
  libGL,
  libx11,
  libxcursor,
  libxi,
  libxrandr,
  src,
  version,
}:

let
  # dlopen()ed at run time by the GUI (winit, wgpu), so they go on its RUNPATH.
  runtimeLibs = [
    wayland
    libxkbcommon
    vulkan-loader
    libGL
    libx11
    libxcursor
    libxi
    libxrandr
  ];
in
rustPlatform.buildRustPackage {
  pname = "tokenburn";
  inherit version src;

  cargoLock.lockFile = "${src}/Cargo.lock";

  cargoBuildFlags = [
    "-p" "tokenburn"
    "-p" "tokenburn-tui"
    "-p" "tokenburn-gui"
    "-p" "tokenburn-web"
  ];

  nativeBuildInputs = [ pkg-config perl ];
  buildInputs = [ sqlite zstd zlib fontconfig ]
    ++ lib.optionals stdenv.hostPlatform.isLinux [ libxkbcommon wayland libx11 ];

  # The test suite runs in CI; it needs writable homes.
  doCheck = false;

  postInstall = ''
    install -Dm644 packaging/linux/io.github.sorinirimies.TokenBurn.desktop -t $out/share/applications
    install -Dm644 packaging/linux/io.github.sorinirimies.TokenBurn.metainfo.xml -t $out/share/metainfo
    install -Dm644 assets/icons/tokenburn.svg $out/share/icons/hicolor/scalable/apps/io.github.sorinirimies.TokenBurn.svg
    for n in 16 22 24 32 48 64 96 128 256 512; do
      install -Dm644 assets/icons/tokenburn-$n.png $out/share/icons/hicolor/''${n}x''${n}/apps/io.github.sorinirimies.TokenBurn.png
    done
  '';

  postFixup = lib.optionalString stdenv.hostPlatform.isLinux ''
    patchelf --add-rpath ${lib.makeLibraryPath runtimeLibs} $out/bin/tokenburn-gui
  '';

  meta = {
    description = "Token and cost usage of AI coding tools: command line, terminal UI, desktop GUI, web dashboard";
    homepage = "https://github.com/sorinirimies/tokenburn";
    license = lib.licenses.mit;
    mainProgram = "tokenburn";
    platforms = lib.platforms.linux ++ lib.platforms.darwin;
  };
}
