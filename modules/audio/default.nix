{mkTarget, ...}:
mkTarget "audio" {
  description = "Audio support";
  includes = ["pipewire" "pipewire-bluez"];
}
