{
  description = "Bitcoin DNS seeder";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixpkgs-unstable";
  };

  outputs = { self, nixpkgs }:
    let
      buildSeeder = pkgs: pkgs.pkgsStatic.stdenv.mkDerivation {
        pname = "bitcoin-seeder";
        version = "0.1.0";
        src = ./.;
        buildInputs = [
          pkgs.pkgsStatic.openssl
          pkgs.pkgsStatic.boost
        ];
        postPatch = ''
          sed -i 's|g++|$(CXX)|g' Makefile
          echo '#ifndef BITCOIN_STRLCPY_H' > strlcpy.h
          echo '#define BITCOIN_STRLCPY_H' >> strlcpy.h
          echo '#include <string.h>' >> strlcpy.h
          echo '#endif' >> strlcpy.h
        '';
        installPhase = ''
          mkdir -p $out/bin
          cp dnsseed $out/bin/
        '';
      };
      pkgs-x86 = nixpkgs.legacyPackages.x86_64-linux;
    in {
      packages.x86_64-linux = {
        default = buildSeeder pkgs-x86;
        aarch64 = buildSeeder pkgs-x86.pkgsCross.aarch64-multiplatform;
      };
      packages.aarch64-linux = {
        default = buildSeeder nixpkgs.legacyPackages.aarch64-linux;
      };
    };
}
