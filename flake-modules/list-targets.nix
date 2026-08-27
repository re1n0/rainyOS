{
  lib,
  self,
  ...
}: {
  perSystem = {pkgs, ...}: {
    apps.list-targets = let
      targetMetaJSON = pkgs.writeText "target-meta.json" (builtins.toJSON self.targetMeta);
    in {
      type = "app";
      program = toString (pkgs.writeShellScript "list-targets" ''
        ${lib.getExe pkgs.jq} -r '
          to_entries[]
          | select((.value.includes | length) + (.value.excludes | length) > 0)
          | "\(.key): \(.value.description) [includes: \(.value.includes | join(", ")) excludes: \(.value.excludes | join(", ")) platforms: \(.value.platforms // [] | join(", "))]"
        ' ${targetMetaJSON}
      '');
    };
  };
}
