{mkTarget, ...}:
mkTarget "tui" {
  description = "Terminal-based UI tools";
  includes = ["yazi" "pass" "termfilepickers"];
}
