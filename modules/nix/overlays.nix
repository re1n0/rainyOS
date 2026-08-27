{self, ...}: {
  flake.nixosModules.overlays = {lib, ...}: {
    nixpkgs.overlays = lib.mkForce [
      self.overlays.default

      (_prev: final: {
        inherit
          (final.lixPackageSets.git)
          # keep-sorted start
          aws-sdk-cpp
          boehmgc
          colmena
          editline
          nil
          nix-direnv
          nix-du
          nix-eval-jobs
          nix-fast-build
          nix-init
          nix-serve-ng
          nix-update
          nixos-rebuild-ng
          nixpkgs-review
          nixpkgs-reviewFull
          nurl
          # keep-sorted end
          ;
      })
    ];
  };
}
