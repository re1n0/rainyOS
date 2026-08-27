{mkTarget, ...}:
mkTarget "performance" {
  description = "Performance tuning";
  includes = ["mesa-git" "linux-cachyos" "ananicy"];
}
