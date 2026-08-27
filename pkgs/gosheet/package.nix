{
  lib,
  buildGoModule,
  fetchFromGitHub,
  nix-update-script,
}:
buildGoModule (_finalAttrs: {
  pname = "gosheet";
  version = "0-unstable-2026-11-13";
  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "drclcomputers";
    repo = "GoSheet";
    rev = "1c72f43bd44f456eb17f3c4537e80775e9c6d4d1";
    hash = "sha256-eAszFUQZVrsK+pXFB/MVug33/pWHS9THx2qpbuQ+c2A=";
  };

  vendorHash = "sha256-JZof/jOEBr/FSJLIq4+A1FOkeiRf83Q6TCu+02y/cfY=";

  ldflags = ["-s"];

  passthru.updateScript = nix-update-script {
    extraArgs = ["--version=branch"];
  };

  meta = {
    description = "A powerful CLI spreadsheet editor";
    homepage = "https://github.com/drclcomputers/GoSheet";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [rein];
    mainProgram = "gosheet";
  };
})
