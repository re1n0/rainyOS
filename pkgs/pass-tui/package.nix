{
  lib,
  rustPlatform,
  fetchFromGitea,
  gpgme,
  libgpg-error,
  pkg-config,
  stdenv,
  wayland,
  nix-update-script,
}:
rustPlatform.buildRustPackage (finalAttrs: {
  pname = "pass-tui";
  version = "0.1.2";
  __structuredAttrs = true;

  src = fetchFromGitea {
    domain = "codeberg.org";
    owner = "frofor";
    repo = "pass-tui";
    tag = "v${finalAttrs.version}";
    hash = "sha256-lXf/NtYeHXMRqXzUdaVKDaUKEc1r0OHGts7XL/R+gnU=";
  };

  cargoHash = "sha256-zdUSd0br6LEGFxn5/24+YfMnWhW9LK/VXqX48a2Vxo0=";

  nativeBuildInputs = [
    gpgme
    libgpg-error
    pkg-config
  ];

  buildInputs =
    [
      gpgme
      libgpg-error
    ]
    ++ lib.optionals stdenv.hostPlatform.isLinux [
      wayland
    ];

  passthru.updateScript = nix-update-script {};

  meta = {
    description = "Unix-style TUI password manager implementing the Password Store standard";
    homepage = "https://codeberg.org/frofor/pass-tui";
    license = lib.licenses.agpl3Only;
    maintainers = with lib.maintainers; [rein];
    mainProgram = "pass-tui";
  };
})
