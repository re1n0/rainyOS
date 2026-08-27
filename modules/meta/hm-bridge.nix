_: {
  flake.homeManagerModules.meta-bridge = {
    lib,
    osConfig ? null,
    ...
  }: {
    config = lib.mkIf (osConfig != null) {
      meta.targetEnabled = osConfig.rainy.targetEnabled;
    };
  };
}
