{mkTarget, ...}:
mkTarget "bluetooth" {
  description = "Bluetooth support";
  includes = ["bluez"];
}
