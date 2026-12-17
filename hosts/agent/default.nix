# Disposable headless box for running coding agents.
# Nothing personal lives here: no desktop, no Home Manager dotfiles, no secrets.
# Rebuild it from this repo after any wipe.
{
  config,
  lib,
  pkgs,
  inputs,
  username,
  host,
  ...
}:
let
  # Same pnpmDeps pin as modules/home/dsh.nix; the repo builds dsh with this
  # override because nixpkgs' fetchPnpmDeps output differs from the input's.
  dsh = inputs.dsh-nix.packages.${pkgs.stdenv.hostPlatform.system}.dsh.overrideAttrs (old: {
    pnpmDeps = old.pnpmDeps.overrideAttrs (_: {
      outputHash = "sha256-jfwS/aAMqNNS4MY/+OX0DhqnHzuYLDF/qd6E+vq1P4c=";
    });
  });

  # Wipe everything agent-generated while keeping the repo at ~/nixos.
  agent-reset = pkgs.writeShellScriptBin "agent-reset" ''
    set -euo pipefail
    if [ "''${EUID}" -ne 0 ]; then
      echo "run with sudo: sudo agent-reset --yes" >&2
      exit 1
    fi
    if [ "''${1:-}" != "--yes" ]; then
      echo "This deletes all of /home/${username} except ~/nixos, and Docker/containerd state." >&2
      echo "Re-run with: sudo agent-reset --yes" >&2
      exit 1
    fi
    systemctl stop docker.socket docker.service containerd.service 2>/dev/null || true
    shopt -s dotglob nullglob
    for entry in /home/${username}/*; do
      if [ "$entry" = "/home/${username}/nixos" ]; then
        continue
      fi
      rm -rf -- "$entry"
    done
    rm -rf -- /var/lib/docker /var/lib/containerd
    echo "Agent state wiped. Repo kept at /home/${username}/nixos."
  '';
in
{
  imports = [
    ./hardware-configuration.nix
    ../../modules/core/nixpkgs.nix
  ];

  # --- Boot -------------------------------------------------------------
  boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;
  # Keep the 512 MiB ESP from filling with old generations.
  boot.loader.systemd-boot.configurationLimit = 5;
  boot.kernelPackages = pkgs.linuxPackages_latest;

  # Cap tmpfs so agent build junk cannot consume all 4 GiB.
  boot.tmp.useTmpfs = true;
  boot.tmp.tmpfsSize = "1G";

  # --- 4 GiB memory tuning ---------------------------------------------
  zramSwap = {
    enable = true;
    algorithm = "zstd";
    memoryPercent = 100;
    priority = 100;
  };
  boot.kernel.sysctl = {
    "vm.swappiness" = 180;
    "vm.vfs_cache_pressure" = 50;
    "vm.page-cluster" = 0;
    "vm.watermark_scale_factor" = 125;
  };

  # Keep evaluation from spawning too many concurrent builds on a small box.
  nix.settings = {
    experimental-features = [
      "nix-command"
      "flakes"
    ];
    allowed-users = [ username ];
    max-jobs = 2;
    cores = 2;
  };
  nix.gc = {
    automatic = true;
    dates = "weekly";
    options = "--delete-older-than 14d";
  };
  nix.optimise.automatic = true;

  documentation.enable = false;
  services.journald.settings = {
    Journal = {
      SystemMaxUse = "200M";
    };
  };

  # --- System -----------------------------------------------------------
  system.stateVersion = "26.11";
  time.timeZone = "Europe/Moscow";
  i18n.defaultLocale = "en_US.UTF-8";
  console.keyMap = "us";

  # Kernel TTY cannot load TTF; kmscon gives a userspace console with
  # fontconfig, so the physical laptop TTY can use JetBrains Mono Nerd Font.
  fonts.fontconfig.enable = true;
  fonts.packages = [ pkgs.nerd-fonts.jetbrains-mono ];
  services.kmscon = {
    enable = true;
    config = {
      font-name = "JetBrainsMono Nerd Font Mono";
      font-size = 30;
      term = "xterm-256color";
    };
  };

  networking.hostName = host;
  networking.networkmanager.enable = true;
  networking.firewall = {
    enable = true;
    # Tailscale SSH/ICMP/other traffic must not be dropped on tailscale0.
    trustedInterfaces = [ "tailscale0" ];
  };

  # Stop Wi-Fi power saving from dropping idle Tailscale/DERP connections.
  networking.networkmanager.settings.connection."wifi.powersave" = 2;

  # Prefer IPv4 like modules/core/network.nix on the main host (fixes slow or
  # broken cache.nixos.org fetches over IPv6).
  environment.etc."gai.conf".text = ''
    precedence ::ffff:0:0/96  100
  '';

  # Reachable from the main machine behind the university NAT via tailnet.
  services.tailscale = {
    enable = true;
    openFirewall = true;
  };

  # Key-only SSH for working from another machine. Add your public key under
  # users.users.${username}.openssh.authorizedKeys.keys, or use the local TTY.
  services.openssh = {
    enable = true;
    settings = {
      PasswordAuthentication = false;
      KbdInteractiveAuthentication = false;
      PermitRootLogin = "no";
    };
  };

  hardware.enableRedistributableFirmware = true;
  services.tlp.enable = true;
  services.fstrim.enable = true;

  # Haier laptops commonly ship Realtek Wi-Fi. Disable power-save/ASPM modes
  # that cause link drops and kill Tailscale behind the campus NAT.
  boot.extraModprobeConfig = ''
    options rtw88_pci disable_aspm=1 disable_msi=1
    options rtw88_core disable_lps_deep=1
    options rtl8723be fwlps=0 ips=0 swlps=0 aspm=0
    options rtl8188ee fwlps=0 ips=0 swlps=0 aspm=0
    options rtl8192ee fwlps=0 ips=0 swlps=0 aspm=0
    options rtl8821ae fwlps=0 ips=0 swlps=0 aspm=0
  '';

  # Lid close: do not suspend. Blank panel backlight via ACPI instead.
  services.logind.settings.Login = {
    HandleLidSwitch = "ignore";
    HandleLidSwitchExternalPower = "ignore";
    HandleLidSwitchDocked = "ignore";
  };
  services.acpid = {
    enable = true;
    lidEventCommands = ''
      case "$1" in
        *close*)
          for b in /sys/class/backlight/*; do
            [ -d "$b" ] || continue
            if [ ! -f /run/lid-backlight ]; then
              cat "$b/brightness" > /run/lid-backlight 2>/dev/null || true
            fi
            echo 0 > "$b/brightness" 2>/dev/null || true
            echo 4 > "$b/bl_power" 2>/dev/null || true
          done
          ;;
        *open*)
          for b in /sys/class/backlight/*; do
            [ -d "$b" ] || continue
            echo 0 > "$b/bl_power" 2>/dev/null || true
            if [ -f /run/lid-backlight ]; then
              cat /run/lid-backlight > "$b/brightness" 2>/dev/null || true
            fi
          done
          rm -f /run/lid-backlight
          ;;
      esac
    '';
  };

  # --- User (no personal dotfiles / secrets) ----------------------------
  users.mutableUsers = true;
  users.users.${username} = {
    isNormalUser = true;
    description = username;
    shell = pkgs.zsh;
    # Change immediately after first login with `passwd`.
    initialPassword = "agent";
    # Start user services (OpenCode background server) at boot without login.
    linger = true;
    extraGroups = [
      "wheel"
      "networkmanager"
      "docker"
      "video"
      "render"
    ];

    # Public key of the main machine (~/.ssh/id_ed25519).
    openssh.authorizedKeys.keys = [
      "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAICBjZewTTCeZBZeG8EE5N4NjMdISnna+57fZAS35AQhL abeb-arch@archlinux"
    ];
  };

  users.motd = ''
    Sacrificial agent box (${host}) — no personal secrets belong here.
    Rebuild: sudo nixos-rebuild switch --flake ~/nixos#${host}
  '';

  # Keep the OpenCode background server (and its paired web/app sessions and
  # remote tunnel) alive across reboots. The pairing password and tunnel route
  # persist in ~/.config/opencode/service.json.
  systemd.user.services.opencode = {
    description = "OpenCode background server";
    wantedBy = [ "default.target" ];
    environment = {
      OPENCODE_DISABLE_AUTOUPDATE = "true";
    };
    serviceConfig = {
      Type = "simple";
      WorkingDirectory = "/home/${username}";
      ExecStart = "${pkgs.opencode}/bin/opencode serve --service";
      Restart = "always";
      RestartSec = 3;
    };
  };

  # Install host context for agents, and link it into every agent CLI's
  # global instruction path so it loads from any working directory.
  environment.etc."agent/AGENT.md".source = ./AGENT.md;
  systemd.tmpfiles.rules = [
    "d /home/${username}/.claude 0755 ${username} users -"
    "L+ /home/${username}/.claude/CLAUDE.md - - - - /etc/agent/AGENT.md"
    "d /home/${username}/.codex 0755 ${username} users -"
    "L+ /home/${username}/.codex/AGENTS.md - - - - /etc/agent/AGENT.md"
    "d /home/${username}/.config/opencode 0755 ${username} users -"
    "L+ /home/${username}/.config/opencode/AGENTS.md - - - - /etc/agent/AGENT.md"
    "d /home/${username}/.gemini 0755 ${username} users -"
    "L+ /home/${username}/.gemini/GEMINI.md - - - - /etc/agent/AGENT.md"
    "L+ /home/${username}/AGENTS.md - - - - /etc/agent/AGENT.md"
  ];

  programs.zsh.enable = true;
  programs.zsh.interactiveShellInit = ''
    alias nrs='sudo nixos-rebuild switch --flake ~/nixos#${host}'
    alias nrb='sudo nixos-rebuild boot --flake ~/nixos#${host}'
    alias nrt='sudo nixos-rebuild test --flake ~/nixos#${host}'
    alias nrd='nixos-rebuild dry-activate --flake ~/nixos#${host}'
    alias ngc='sudo nix-collect-garbage -d'
    alias gens='sudo nix-env --list-generations --profile /nix/var/nix/profiles/system'
  '';
  programs.git.enable = true;
  programs.nix-ld.enable = true;
  programs.direnv = {
    enable = true;
    nix-direnv.enable = true;
  };

  # Containers are the intended sandbox boundary for untrusted agent commands.
  virtualisation.docker = {
    enable = true;
    autoPrune = {
      enable = true;
      dates = "weekly";
    };
  };

  # --- Agent and development tooling ------------------------------------
  environment.systemPackages = with pkgs; [
    # Agent CLIs
    claude-code # unfree, allowed via modules/core/nixpkgs.nix
    codex
    opencode
    antigravity-cli
    dsh

    # Sandbox / containers
    bubblewrap
    docker-compose
    docker-buildx

    # Basic dev toolchain
    git
    gh
    curl
    wget
    jq
    yq
    ripgrep
    fd
    fzf
    tmux
    neovim
    nodejs
    python3
    uv
    gcc
    gnumake
    pkg-config
    direnv
    nix-direnv

    # Disposable-state helper
    agent-reset

    # Diagnostics and shell helpers
    htop
    btop
    unzip
    zip
    file
    rsync
    less
    psmisc
    strace
    lsof
    openssh
  ];
}
