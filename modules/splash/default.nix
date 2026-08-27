{mkTarget, ...}:
mkTarget "splash" {
  description = "Boot splash screen";
  includes = ["plymouth"];
}
