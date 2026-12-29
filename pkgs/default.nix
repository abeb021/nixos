{ pkgs, ... }:
{
  simplicity-sddm-theme = pkgs.callPackage ./simplicity-sddm-theme.nix { };
  bloodshot = pkgs.callPackage ./bloodshot.nix { };
}
