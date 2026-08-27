{lib}: targetMeta: {
  userEnable ? [],
  userDisable ? [],
  profileEnable ? [],
  profileDisable ? [],
}: let
  allNames = builtins.attrNames targetMeta;

  unknown = name: "Unknown target '${name}'. Available: ${lib.concatStringsSep ", " (builtins.sort (a: b: a < b) allNames)}";

  directRefs =
    userEnable
    ++ userDisable
    ++ profileEnable
    ++ profileDisable
    ++ builtins.concatLists (map (name: let
      m = targetMeta.${name};
    in
      (m.includes or []) ++ (m.excludes or []))
    allNames);

  _validation =
    lib.foldl' (acc: name:
      if builtins.hasAttr name targetMeta
      then acc
      else throw (unknown name))
    true
    directRefs;

  cycleCheck = name: inPath:
    if builtins.elem name inPath
    then throw "Include cycle detected: ${lib.concatStringsSep " -> " (inPath ++ [name])}"
    else
      builtins.foldl' (acc: next:
        if !builtins.hasAttr next targetMeta
        then acc
        else cycleCheck next (inPath ++ [name]))
      true (targetMeta.${name}.includes or []);

  _cyclesOK = builtins.foldl' (_acc: n: cycleCheck n []) true allNames;

  rawSeeds =
    (map (n: {
        name = n;
        priority = 1;
      })
      userEnable)
    ++ (map (n: {
      name = n;
      priority = 2;
    }) (lib.subtractLists userEnable profileEnable));

  seeds = builtins.foldl' (acc: {
    name,
    priority,
  }:
    if !(acc ? ${name}) || acc.${name} > priority
    then acc // {${name} = priority;}
    else acc) {}
  rawSeeds;

  propagate = excluded: enabledSeeds: let
    step = enabled:
      lib.foldl' (acc: name: let
        pri = acc.${name};
      in
        builtins.foldl' (a: inc: let
          newPri = pri + 1;
        in
          if builtins.elem inc excluded
          then a
          else if !(a ? ${inc})
          then a // {${inc} = newPri;}
          else if newPri < a.${inc}
          then a // {${inc} = newPri;}
          else a)
        acc (targetMeta.${name}.includes or []))
      enabled (builtins.attrNames enabled);
    loop = enabled: let
      next = step enabled;
    in
      if next == enabled
      then enabled
      else loop next;
  in
    loop enabledSeeds;

  applyDisables = enabled:
    lib.filterAttrs (name: pri:
      !(builtins.elem name userDisable && pri > 1)
      && !(builtins.elem name profileDisable && pri > 2))
    enabled;

  loop = excluded: let
    filteredSeeds = lib.foldl' (acc: name: let
      p = seeds.${name};
    in
      if builtins.elem name excluded
      then acc
      else if (builtins.elem name userDisable) && p > 1
      then acc
      else if (builtins.elem name profileDisable) && p > 2
      then acc
      else acc // {${name} = p;}) {} (builtins.attrNames seeds);

    propagated = propagate excluded filteredSeeds;
    afterDisables = applyDisables propagated;
    final = lib.filterAttrs (name: _: !(builtins.elem name excluded)) afterDisables;

    excluders = builtins.sort (a: b: let
      pa = final.${a};
      pb = final.${b};
    in
      pa < pb || (pa == pb && a < b))
    (lib.filter (n: (targetMeta.${n}.excludes or []) != []) (builtins.attrNames final));

    viol =
      lib.findFirst (n: let
        p = final.${n};
      in
        lib.any (y: (final ? ${y}) && final.${y} == p) (targetMeta.${n}.excludes or []))
      null
      excluders;

    removable =
      lib.findFirst (n: let
        p = final.${n};
      in
        lib.any (y: (final ? ${y}) && final.${y} > p) (targetMeta.${n}.excludes or []))
      null
      excluders;

    victimOf = n: let
      p = final.${n};
    in
      lib.findFirst (y: (final ? ${y}) && final.${y} > p) null (targetMeta.${n}.excludes or []);

    victim =
      if removable != null
      then victimOf removable
      else null;
  in
    if viol != null
    then throw "Incompatible targets enabled with the same priority: '${viol}' excludes ${lib.concatStringsSep ", " (lib.filter (y: (final ? ${y}) && final.${y} == final.${viol}) (targetMeta.${viol}.excludes or []))}"
    else if victim != null
    then loop (excluded ++ [victim])
    else final;

  final = loop [];
in
  assert _validation == true;
  assert _cyclesOK == true;
    lib.sort (a: b: a < b) (builtins.attrNames final)
