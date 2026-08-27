_: {
  flake.homeManagerModules.meta = {lib, ...}: {
    options.meta = {
      targetEnabled = lib.mkOption {
        type = lib.types.listOf lib.types.str;
        default = [];
      };
    };
  };
}
