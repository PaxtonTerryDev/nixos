{
  description = "Dev shell for Formitable (ucg-formitable)";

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
            # Matches .nvmrc / package.json engines.node (26.15.1).
            pkgs.nodejs_26
            # Resolves TypeScript from the project's own node_modules first.
            pkgs.typescript-language-server
            # Prisma 7 uses driver adapters for queries, but `prisma generate`/`migrate`
            # still shell out to a schema-engine binary; nixpkgs' build is the only one
            # that runs on NixOS (Prisma's own download has no NixOS target).
            pkgs.prisma-engines
            pkgs.openssl
          ];

          shellHook = ''
            export PRISMA_SCHEMA_ENGINE_BINARY="${pkgs.prisma-engines}/bin/schema-engine"
          '';
        };
      });
}
