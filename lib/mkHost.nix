{inputs}: {
  hostname,
  system,
  path,
  defaults ? {},
}: let
  inherit (inputs) self nixpkgs;
  inherit (nixpkgs) lib;

  profiles = import ../profiles;
  resolveTargets = import ./resolveTargets.nix {inherit lib;};

  settingsFile = path + "/settings.toml";
  secretsDir = path + "/secrets";

  hostToml =
    lib.recursiveUpdate defaults
    (lib.optionalAttrs (builtins.pathExists settingsFile)
      (fromTOML (builtins.readFile settingsFile)));

  profileName = hostToml.profile or null;
  profile =
    if profileName != null
    then profiles.${profileName}
    else {
      enable = [];
      disable = [];
    };

  tomlTargets = hostToml.targets or {};
  userEnable = tomlTargets.enable or [];
  userDisable = tomlTargets.disable or [];

  resolveFor = ownEnable: ownDisable:
    resolveTargets self.targetMeta {
      userEnable = userEnable ++ ownEnable;
      userDisable = userDisable ++ ownDisable;
      profileEnable = profile.enable or [];
      profileDisable = profile.disable or [];
    };

  settings = removeAttrs hostToml ["profile" "targets" "target" "specializations"];
  settingsModule = lib.optionalAttrs (settings != {}) {rainy.settings = settings;};

  mkModuleFor = cfg: isBase: let
    ownTargets = cfg.targets or {};
    ownEnable =
      if isBase
      then []
      else ownTargets.enable or [];
    ownDisable =
      if isBase
      then []
      else ownTargets.disable or [];
  in
    {rainy.targetEnabled = resolveFor ownEnable ownDisable;}
    // lib.optionalAttrs (cfg ? target) {rainy.target = cfg.target;};

  tomlSpecializations = hostToml.specializations or {};

  targets = self.lib.selectTargets system self.targetMeta;
  available = name:
    if self.targetMeta ? ${name}
    then targets ? ${name}
    else true;

  nixosImports = lib.attrValues (lib.filterAttrs available self.nixosModules);
  hmImports = lib.attrValues (lib.filterAttrs available self.homeManagerModules);

  secretFiles =
    if builtins.pathExists secretsDir
    then lib.filterAttrs (n: t: t == "regular" && lib.hasSuffix ".age" n) (builtins.readDir secretsDir)
    else {};
  vaultixSecrets =
    lib.mapAttrs'
    (file: _:
      lib.nameValuePair
      (lib.removeSuffix ".age" file)
      {file = secretsDir + "/${file}";})
    secretFiles;
in
  nixpkgs.lib.nixosSystem {
    inherit system;
    specialArgs = {inherit inputs;};
    modules =
      [
        {imports = nixosImports;}
        {
          home-manager = {
            extraSpecialArgs = {inherit inputs;};
            useUserPackages = true;
            useGlobalPkgs = true;
          };
          home-manager.sharedModules =
            [{imports = hmImports;}]
            ++ lib.optional (builtins.pathExists (path + "/apps.nix")) (path + "/apps.nix")
            ++ lib.optional (builtins.pathExists (path + "/home-overrides.nix")) (path + "/home-overrides.nix");
        }
        {networking.hostName = hostname;}
        (mkModuleFor hostToml true)
        settingsModule
        {vaultix.secrets = vaultixSecrets;}
      ]
      ++ lib.optional (builtins.pathExists (path + /overrides.nix)) (path + /overrides.nix)
      ++ lib.mapAttrsToList
      (name: cfg: {specialisation.${name}.configuration = mkModuleFor cfg false;})
      tomlSpecializations;
  }
