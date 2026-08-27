{lib, ...}: {
  options.flake.targetMeta = lib.mkOption {
    type = lib.types.attrsOf (lib.types.submodule {
      options = {
        includes = lib.mkOption {
          type = lib.types.listOf lib.types.str;
          default = [];
        };
        excludes = lib.mkOption {
          type = lib.types.listOf lib.types.str;
          default = [];
        };
        description = lib.mkOption {
          type = lib.types.str;
          default = "";
        };
        platforms = lib.mkOption {
          type = lib.types.listOf lib.types.str;
          default = [];
        };
      };
    });
    default = {};
  };

  config = {
    flake.nixosModules.target-enabled = {lib, ...}: {
      options.rainy.targetEnabled = lib.mkOption {
        type = lib.types.listOf lib.types.str;
        default = [];
        description = "Targets enabled for this host (lib/resolveTargets.nix).";
      };
    };
  };
}
