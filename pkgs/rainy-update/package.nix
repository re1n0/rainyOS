{
  lib,
  python3Packages,
  git,
  nix,
  pyforgejo,
}:
python3Packages.buildPythonApplication {
  pname = "rainy-update";
  version = "0.1.0";
  pyproject = true;

  src = ./package;

  build-system = with python3Packages; [
    setuptools
  ];

  dependencies = with python3Packages; [
    pygithub
    pyforgejo
  ];

  makeWrapperArgs = [
    "--prefix"
    "PATH"
    ":"
    (lib.makeBinPath [
      git
      nix
    ])
  ];

  passthru.updateScript = {};

  meta = {
    description = "Batch-run passthru.updateScript for flake packages and commit per nixpkgs convention";
    license = lib.licenses.gpl3Plus;
    maintainers = with lib.maintainers; [rein];
    mainProgram = "rainy-update";
  };
}
