{mkTarget, ...}:
mkTarget "zfs" {
  description = "ZFS filesystems";
  includes = ["linux-zfs"];
}
