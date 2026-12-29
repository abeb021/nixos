# Blood Media Player (flake input github:abeb021/blood-mp).
# devBinary points at the local checkout build for live iteration without a Home Manager switch.
# MIME associations are managed explicitly here (restored from the pre-Home-Manager
# ~/.config/mimeapps.list.hm-bak): enabling xdg.mimeApps makes Home Manager own
# ~/.config/mimeapps.list, so every association we care about must be declared here.
{ inputs, lib, ... }:
let
  videoMimeTypes = [
    "video/mp4"
    "video/x-matroska"
    "video/webm"
    "video/ogg"
    "video/quicktime"
    "video/x-msvideo"
    "video/x-flv"
    "video/mpeg"
    "video/mp2t"
    "video/3gpp"
    "video/x-ms-wmv"
    "video/x-ms-asf"
    "video/x-m4v"
  ];

  addedAssociations = {
    "inode/directory" = [ "org.gnome.Nautilus.desktop" ];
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

  defaultApplications = {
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
    defaultForVideo = false;
  };

  xdg.mimeApps = {
    enable = true;
    associations.added =
      addedAssociations
      // lib.genAttrs (builtins.filter (mime: mime != "video/mp4") videoMimeTypes) (_: [
        "blood-mp.desktop"
      ]);
    defaultApplications = defaultApplications // lib.genAttrs videoMimeTypes (_: "blood-mp.desktop");
  };
}
