{mkTarget, ...}:
mkTarget "plymouth" {
  description = "Plymouth boot splash image";

  nixos = {
    boot = {
      plymouth.enable = true;
      kernelParams = [
        "splash"
      ];
    };
  };
}
