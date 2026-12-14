{
  description = "Scidb chess database application";

  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
  inputs.nix-appimage = {
    url = "github:ralismark/nix-appimage";
    inputs.nixpkgs.follows = "nixpkgs";
  };

  outputs = { self, nixpkgs, nix-appimage }:
    let
      system = "x86_64-linux";
      pkgs = import nixpkgs { inherit system; config.allowUnfree = true; };
    in {
      packages.${system} = rec {
        scidb = pkgs.callPackage ./nix/package.nix {
          src = self;
          vistaFonts = pkgs."vista-fonts";
          berserk = pkgs.callPackage ./nix/berserk.nix {};
          koivisto = pkgs.callPackage ./nix/koivisto.nix {};
        };
        appimage = nix-appimage.lib.${system}.mkAppImage {
          program = pkgs.lib.getExe scidb;
          apprun = pkgs.pkgsStatic.runCommandCC "AppRun" {} ''
            mkdir -p "$out/mountroot"
            cp ${nix-appimage}/appruns/userns-chroot/main.c main.c
            substituteInPlace main.c \
              --replace-fail 'strprintf("%s/nix", appdir)' 'strprintf("%s/nix/store", appdir)'
            $CC main.c -o "$out/AppRun"
          '';
        };
        default = scidb;
      };
    };
}
