{
  description = "xp-copy-animation — hijack the Windows XP file-copy dialog's animation with your own sprite (Win32, mingw-w64)";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    flake-utils.url = "github:numtide/flake-utils";
  };

  outputs = { self, nixpkgs, flake-utils }:
    flake-utils.lib.eachDefaultSystem (system:
      let
        pkgs = import nixpkgs { inherit system; };
        # i686 Windows cross-toolchain. This is an XP-era artifact (the copy dialog's
        # SysAnimate32 control), so we stamp the PE subsystem 5.1 to load on real XP.
        mingw = pkgs.pkgsCross.mingw32.buildPackages;
      in {
        # `nix build` -> ./result/bin/copyanim.exe (run it in a Windows XP VM).
        packages.default = pkgs.stdenvNoCC.mkDerivation {
          pname = "xp-copy-animation";
          version = "1.0";
          src = ./.;
          nativeBuildInputs = [ mingw.gcc mingw.binutils ];
          buildPhase = ''
            i686-w64-mingw32-gcc src/copyanim.c -o copyanim.exe \
              -O2 -s -Isrc -mconsole -lgdi32 -luser32 -lmsimg32 -lshell32 \
              -D_WIN32_WINNT=0x0501 \
              -Wl,--major-subsystem-version=5,--minor-subsystem-version=1
          '';
          installPhase = ''
            mkdir -p $out/bin
            cp copyanim.exe $out/bin/
          '';
        };

        # `nix develop` -> a shell with the cross-compiler + make on PATH.
        devShells.default = pkgs.mkShell {
          nativeBuildInputs = [ mingw.gcc mingw.binutils pkgs.gnumake ];
        };

        formatter = pkgs.nixfmt-rfc-style;
      });
}
