{
  description = "Nix flake package for Simon Willison's showboat CLI";

  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";

  outputs =
    { self, nixpkgs, ... }:
    let
      systems = [
        "x86_64-linux"
        "aarch64-linux"
        "x86_64-darwin"
        "aarch64-darwin"
      ];
      forAllSystems = nixpkgs.lib.genAttrs systems;
    in
    {
      packages = forAllSystems (
        system:
        let
          pkgs = nixpkgs.legacyPackages.${system};
          showboat = pkgs.buildGoModule rec {
            pname = "showboat";
            version = "0.6.1";

            src = pkgs.fetchFromGitHub {
              owner = "simonw";
              repo = "showboat";
              rev = "v${version}";
              hash = "sha256-yYK6j6j7OgLABHLOSKlzNnm2AWzM2Ig76RJypBsBnkI=";
            };

            vendorHash = "sha256-mGKxBRU5TPgdmiSx0DHEd0Ys8gsVD/YdBfbDdSVpC3U=";

            nativeCheckInputs = [ pkgs.python3 ];

            ldflags = [
              "-s"
              "-w"
              "-X main.version=${version}"
            ];

            meta = {
              description = "Create executable demo documents that show and prove an agent's work";
              homepage = "https://github.com/simonw/showboat";
              license = pkgs.lib.licenses.asl20;
              mainProgram = "showboat";
            };
          };
        in
        {
          inherit showboat;
          default = showboat;
        }
      );

      apps = forAllSystems (
        system:
        let
          showboat = self.packages.${system}.showboat;
        in
        {
          showboat = {
            type = "app";
            program = "${showboat}/bin/showboat";
            meta.description = "Run the showboat CLI";
          };
          default = self.apps.${system}.showboat;
        }
      );

      checks = forAllSystems (
        system:
        let
          pkgs = nixpkgs.legacyPackages.${system};
          showboat = self.packages.${system}.showboat;
        in
        {
          help = pkgs.runCommand "showboat-help-check" { } ''
            ${showboat}/bin/showboat --help > $out
            grep -q "showboat - Create executable demo documents" $out
          '';

          smoke = pkgs.runCommand "showboat-smoke-check" { } ''
            export HOME=$TMPDIR/home
            mkdir -p "$HOME"

            ${showboat}/bin/showboat init demo.md "Smoke test"
            ${showboat}/bin/showboat note demo.md "Testing the packaged showboat binary"
            ${showboat}/bin/showboat exec demo.md bash "echo ok"
            ${showboat}/bin/showboat verify demo.md

            grep -q "Testing the packaged showboat binary" demo.md
            grep -q "ok" demo.md
            cp demo.md $out
          '';
        }
      );

      devShells = forAllSystems (
        system:
        let
          pkgs = nixpkgs.legacyPackages.${system};
        in
        {
          default = pkgs.mkShell {
            packages = [
              pkgs.go
              pkgs.gopls
              self.packages.${system}.showboat
            ];
          };
        }
      );
    };
}
