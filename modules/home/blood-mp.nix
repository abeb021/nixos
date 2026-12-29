# Blood Media Player (flake input github:abeb021/blood-mp).
# devBinary points at the local checkout build for live iteration without a Home Manager switch.
{ inputs, ... }:
{
  imports = [ inputs.blood-mp.homeManagerModules.default ];

  programs.blood-mp = {
    enable = true;
    devBinary = "/home/abeb-nix/Programming/blood-mp/build/blood-mp";
  };
}
