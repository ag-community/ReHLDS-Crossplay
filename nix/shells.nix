{
  perSystem =
    {
      releasePkgs,
      ...
    }:
    let
      toolchain = releasePkgs.pkgsi686Linux.gcc;
    in
    {
      devShells.default = releasePkgs.mkShell {
        nativeBuildInputs = [
          releasePkgs.cmake
          releasePkgs.gnumake
          releasePkgs.git
          releasePkgs.just
          releasePkgs.rsync
          releasePkgs.patchelf
          toolchain
        ];

        shellHook = ''
          # Nix -Wformat-security/-Werror=format-security conflicts with -Wno-format (rehlds/CMakeLists.txt)
          export NIX_HARDENING_ENABLE=""

          # gcc 9 has no LTO (HLTV uses -flto) and binutils 2.31 can't link -fno-plt, so we override both
          export NIX_CFLAGS_COMPILE="''${NIX_CFLAGS_COMPILE:-} -fno-lto -fplt"

          # Without this, tests can't load the prebuilt libsteam_api.so
          export LD_LIBRARY_PATH="$PWD/rehlds/lib/linux32''${LD_LIBRARY_PATH:+:$LD_LIBRARY_PATH}"

          echo "ReHLDS"
          just --list
        '';
      };
    };
}
