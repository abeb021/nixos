# Tanjun Blood (bloodshell config, flake input github:abeb021/tanjun-blood).
# Override programs.tanjun-blood.checkout with a local clone path for live shell dev.
{ inputs, ... }:
{
  imports = [ inputs.tanjun-blood.homeManagerModules.default ];

  programs.tanjun-blood = {
    enable = true;
    compositor = "niri";
    checkout = "/home/abeb-nix/Programming/tanjun-blood";
  };
}
