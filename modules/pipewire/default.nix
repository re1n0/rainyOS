{
  mkTarget,
  lib,
  ...
}:
mkTarget "pipewire" {
  description = "PipeWire audio";

  nixos = _: {
    services.pulseaudio.enable = lib.mkForce false;

    services.pipewire = {
      enable = true;
      alsa.enable = true;
      alsa.support32Bit = true;
      pulse.enable = true;
      wireplumber.enable = true;
    };
  };
}
