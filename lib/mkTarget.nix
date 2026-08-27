{lib}: name: {
  includes ? [],
  excludes ? [],
  description ? "",
  platforms ? [],
  nixos ? null,
  hm ? null,
}: let
  wrapNixos = cfg: args @ {
    config,
    lib,
    ...
  }: let
    resolved =
      if builtins.isFunction cfg
      then cfg args
      else cfg;
  in {
    options.rainy.target.${name}.enable = lib.mkOption {
      type = lib.types.bool;
      default = builtins.elem name config.rainy.targetEnabled;
    };
    config = lib.mkIf config.rainy.target.${name}.enable resolved;
  };

  wrapHm = cfg: args @ {
    config,
    lib,
    ...
  }: let
    resolved =
      if builtins.isFunction cfg
      then cfg args
      else cfg;
  in {
    options.rainy.target.${name}.enable = lib.mkOption {
      type = lib.types.bool;
      default = builtins.elem name config.meta.targetEnabled;
    };
    config = lib.mkIf config.rainy.target.${name}.enable resolved;
  };
in {
  flake =
    {
      targetMeta.${name} = {
        inherit includes excludes description platforms;
      };
    }
    // lib.optionalAttrs (nixos != null) {nixosModules.${name} = wrapNixos nixos;}
    // lib.optionalAttrs (hm != null) {homeManagerModules.${name} = wrapHm hm;};
}
