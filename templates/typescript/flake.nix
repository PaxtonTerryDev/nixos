{
  description = "TypeScript/Node project dev shell";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.11";
    flake-utils.url = "github:numtide/flake-utils";
  };

  outputs = { self, nixpkgs, flake-utils }:
    flake-utils.lib.eachDefaultSystem (system:
      let
        pkgs = import nixpkgs { inherit system; };
      in
      {
        devShells.default = pkgs.mkShell {
          packages = [
            # Bump this per-project when a project needs a different major.
            pkgs.nodejs_22
            pkgs.typescript
            pkgs.typescript-language-server
          ];
        };
      });
}
