{mkTarget, ...}:
mkTarget "gui" {
  description = "Default graphical user interface apps";
  includes = ["glide-browser" "ghostty"];
}
