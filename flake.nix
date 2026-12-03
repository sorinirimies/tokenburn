{
  description = "TokenBurn: AI token and cost usage (CLI, TUI, GUI, web)";

  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";

  outputs = { self, nixpkgs }:
    let
      systems = [ "x86_64-linux" "aarch64-linux" "x86_64-darwin" "aarch64-darwin" ];
      forAll = f: nixpkgs.lib.genAttrs systems (system: f nixpkgs.legacyPackages.${system});
      version = (builtins.fromTOML (builtins.readFile ./Cargo.toml)).workspace.package.version;
    in
    {
      packages = forAll (pkgs: rec {
        tokenburn = pkgs.callPackage ./packaging/nix/package.nix {
          src = self;
          inherit version;
        };
        default = tokenburn;
      });

      apps = forAll (pkgs:
        let
          pkg = self.packages.${pkgs.stdenv.hostPlatform.system}.tokenburn;
          app = bin: { type = "app"; program = "${pkg}/bin/${bin}"; };
        in
        {
          default = app "tokenburn";
          tokenburn = app "tokenburn";
          tokenburn-tui = app "tokenburn-tui";
          tokenburn-gui = app "tokenburn-gui";
          tokenburn-web = app "tokenburn-web";
        });
    };
}
