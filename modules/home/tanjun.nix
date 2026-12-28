# Tanjun Desktop (bloodshell config, flake input github:abeb021/tanjun-desktop).
# Override programs.tanjun-desktop.checkout with a local clone path for live shell dev.
{ inputs, ... }:
{
  imports = [ inputs.tanjun-desktop.homeManagerModules.default ];

  programs.tanjun-desktop = {
    enable = true;
    compositor = "niri";
    checkout = "/home/abeb-nix/Programming/tanjun-desktop";
  };
}
