# Blood Media Player (flake input github:abeb021/blood-mp).
# devBinary points at the local checkout build for live iteration without a Home Manager switch.
# Enabling xdg.mimeApps makes Home Manager own the whole ~/.config/mimeapps.list (the
# pre-Home-Manager file is at ~/.config/mimeapps.list.hm-bak). The blood-mp module registers
# its video MIME types as both defaults and added associations; the personal non-video
# associations restored from that backup live here.
{ inputs, ... }:
let
  personalAssociations = {
    "inode/directory" = [ "org.gnome.Nautilus.desktop" ];
    # Explicit key overrides the module's mkDefault for video/mp4. Include
    # blood-mp.desktop too so VLC remains in the "Open With" list.
    "video/mp4" = [
      "vlc-2.desktop"
      "blood-mp.desktop"
    ];
    "x-scheme-handler/tg" = [
      "userapp-AyuGram Desktop-SOQDC3.desktop"
      "org.telegram.desktop.desktop"
      "userapp-AyuGram Desktop-C2WEW3.desktop"
    ];
    "x-scheme-handler/tonsite" = [
      "userapp-AyuGram Desktop-62SDC3.desktop"
      "org.telegram.desktop.desktop"
      "userapp-AyuGram Desktop-VVREW3.desktop"
    ];
    "application/pdf" = [
      "zen.desktop"
      "zen-beta.desktop"
      "firefox.desktop"
    ];
    "application/x-executable" = [ "code.desktop" ];
    "application/x-x509-ca-cert" = [ "code.desktop" ];
    "text/x-csrc" = [ "code.desktop" ];
    "image/jpeg" = [ "org.gnome.Loupe.desktop" ];
    "image/webp" = [ "org.gnome.Loupe.desktop" ];
    "application/x-ipynb+json" = [ "code.desktop" ];
    "image/png" = [ "org.gnome.Loupe.desktop" ];
    "application/json" = [ "code.desktop" ];
    "application/x-zerosize" = [ "libreoffice-calc.desktop" ];
    "x-scheme-handler/http" = [
      "firefox.desktop"
      "zen-beta.desktop"
    ];
    "x-scheme-handler/https" = [
      "firefox.desktop"
      "zen-beta.desktop"
    ];
    "x-scheme-handler/chrome" = [
      "firefox.desktop"
      "zen-beta.desktop"
    ];
    "text/html" = [ "firefox.desktop" ];
    "application/x-extension-htm" = [ "firefox.desktop" ];
    "application/x-extension-html" = [ "firefox.desktop" ];
    "application/x-extension-shtml" = [ "firefox.desktop" ];
    "application/xhtml+xml" = [ "firefox.desktop" ];
    "application/x-extension-xhtml" = [ "firefox.desktop" ];
    "application/x-extension-xht" = [ "firefox.desktop" ];
    "application/zip" = [ "org.gnome.FileRoller.desktop" ];
  };

  personalDefaults = {
    "inode/directory" = "org.gnome.Nautilus.desktop";
    "x-scheme-handler/tg" = "userapp-AyuGram Desktop-C2WEW3.desktop";
    "x-scheme-handler/tonsite" = "userapp-AyuGram Desktop-VVREW3.desktop";
    "application/pdf" = "firefox.desktop";
    "text/html" = "firefox.desktop";
    "x-scheme-handler/http" = "firefox.desktop";
    "x-scheme-handler/https" = "firefox.desktop";
    "x-scheme-handler/about" = "zen.desktop";
    "x-scheme-handler/unknown" = "zen.desktop";
    "x-scheme-handler/postman" = "Postman.desktop";
    "text/x-csrc" = "code.desktop";
    "image/jpeg" = "org.gnome.Loupe.desktop";
    "image/webp" = "org.gnome.Loupe.desktop";
    "application/x-ipynb+json" = "code.desktop";
    "image/png" = "org.gnome.Loupe.desktop";
    "x-scheme-handler/claude-cli" = "claude-code-url-handler.desktop";
    "application/json" = "code.desktop";
    "x-scheme-handler/chrome" = "firefox.desktop";
    "application/x-extension-htm" = "firefox.desktop";
    "application/x-extension-html" = "firefox.desktop";
    "application/x-extension-shtml" = "firefox.desktop";
    "application/xhtml+xml" = "firefox.desktop";
    "application/x-extension-xhtml" = "firefox.desktop";
    "application/x-extension-xht" = "firefox.desktop";
  };
in
{
  imports = [ inputs.blood-mp.homeManagerModules.default ];

  programs.blood-mp = {
    enable = true;
    devBinary = "/home/abeb-nix/Programming/blood-mp/build/blood-mp";
    defaultForVideo = true;
  };

  xdg.mimeApps = {
    enable = true;
    associations.added = personalAssociations;
    defaultApplications = personalDefaults;
  };
}
