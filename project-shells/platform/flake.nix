{
  description = "Dev shell for Platform (ucg-platform)";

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
            # Matches package.json engines.node (>=24).
            pkgs.nodejs_24
            # Resolves TypeScript from the project's own node_modules first.
            pkgs.typescript-language-server
            # Used directly by this repo's scripts (e.g. `npm run breaking`).
            pkgs.buf
            # `protoc`, for tonic-build/prost-build in contracts/*/build.rs.
            pkgs.protobuf

            # Rust toolchain for the services/ rewrite (crates/, contracts/*/build.rs, services/*-rs).
            pkgs.cargo
            pkgs.rustc
            pkgs.clippy
            pkgs.rustfmt
            pkgs.rust-analyzer
          ];
        };
      });
}
