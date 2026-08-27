_: {
  flake.nixosModules.nix-settings = {pkgs, ...}: {
    nix.package = pkgs.lixPackageSets.git.lix;

    nix.settings = {
      warn-dirty = false;
      auto-optimise-store = true;
      builders-use-substitutes = true;

      experimental-features = [
        "nix-command"
        "flakes"
      ];
    };
  };
}
