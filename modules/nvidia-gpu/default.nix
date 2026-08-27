{mkTarget, ...}:
mkTarget "nvidia-gpu" {
  description = "NVIDIA GPU support";
  includes = ["nvidia-open"];
}
