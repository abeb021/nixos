# Agent Box Context

You are working on the `agent` NixOS host. Read this before changing system
state or running untrusted commands.

## What this machine is

- **Hostname / flake host:** `agent` (`nixosConfigurations.agent` in `flake.nix`).
- **Purpose:** sacrificial, disposable, headless development box for coding
  agents. It contains no personal desktop, dotfiles, or long-lived secrets.
- **User:** `agent-nix`, home `/home/agent-nix`. This replaces the main machine's
  `abeb-nix` user. Groups: `wheel`, `networkmanager`, `docker`, `video`,
  `render`.
- **Repo:** `/home/agent-nix/nixos` (flakes enabled).
- **Initial password:** `agent` — change it with `passwd` if it has not been
  changed already.
- **No Home Manager:** there is no `~/.zshrc` managed here. System shell config
  is generated into `/etc/zshrc` by NixOS, including the aliases below.
- **No desktop:** no X11/Wayland session. The physical console is `kmscon` with
  JetBrains Mono Nerd Font; otherwise work over SSH/Tailscale.

## Hardware and resource limits

- 4 GiB RAM laptop (Haier), Intel-class hardware, SATA/NVMe disk labels
  `NIXBOOT` (FAT32 ESP) and `NIXROOT` (ext4 root). The disk is not encrypted;
  treat the whole machine as disposable.
- Kernel: `pkgs.linuxPackages_latest` (7.x).
- Memory: `zramSwap` enabled with `zstd`, 100% of RAM. `/tmp` is tmpfs capped at
  1 GiB. Nix builds are limited to `max-jobs = 2`, `cores = 2`.
- Avoid running multiple heavy compilers, browsers, or large container builds at
  once. Check with `free -h`, `zramctl`, `btop`, or `htop`.

## System configuration

- Host config: `/home/agent-nix/nixos/hosts/agent/default.nix`
- Hardware config: `/home/agent-nix/nixos/hosts/agent/hardware-configuration.nix`
- The agent host imports only:
  - `./hardware-configuration.nix`
  - `../../modules/core/nixpkgs.nix` (allowUnfree + `pkgs/` overlay)
- It does **not** import `modules/core/*` or `modules/home/*`. Those belong to
  the separate main `nixos` host. Changes there do not affect this machine.
- Apply changes:

  ```bash
  sudo nixos-rebuild switch --flake ~/nixos#agent
  ```

  Aliases in interactive zsh:

  | Alias | Meaning |
  | --- | --- |
  | `nrs` | switch to `~/nixos#agent` |
  | `nrb` | set next boot to `~/nixos#agent` |
  | `nrt` | test activation |
  | `nrd` | dry-activate |
  | `ngc` | collect Nix garbage |
  | `gens` | list system generations |

- Do not edit `/nix/store` or rely on `/etc` edits; make changes in the repo and
  rebuild.
- `documentation.enable = false`; man pages/docs may be absent.
- System state is persistent on ext4, not impermanent. `agent-reset` wipes user
  state:

  ```bash
  sudo agent-reset --yes
  ```

  **Destructive:** deletes all of `/home/agent-nix` except `~/nixos`, and removes
  `/var/lib/docker` and `/var/lib/containerd`. Never run it unless explicitly
  requested. It stops Docker/containerd first.

## Network and remote access

- NetworkManager is enabled. Wi-Fi power saving is disabled
  (`wifi.powersave = 2`) because it was dropping idle Tailscale links.
- Tailscale is enabled (`services.tailscale.enable = true`, UDP 41641 opened).
  The node hostname is `agent`; find its address with `tailscale status` or
  `tailscale ip -4`. It is reachable behind the university NAT through the
  Tailscale overlay/relay. `tailscale0` is a trusted firewall interface.
- SSH is enabled, key-only:
  - `PasswordAuthentication = false`
  - `KbdInteractiveAuthentication = false`
  - `PermitRootLogin = "no"`
  - Port 22 is open.
  - The main machine's public key is authorized in the host config.
- Do not put private keys, tokens, or `~/.ssh`-style credentials from the main
  machine onto this box. Use short-lived/scoped tokens; the machine is
  disposable and disk-unencrypted.
- `gai.conf` prefers IPv4 for Nix cache fetches. Kernel IPv6 is not disabled.
- Haier laptop Wi-Fi workarounds: Realtek `rtw88`/`rtlwifi` power-save/ASPM
  options are set in `boot.extraModprobeConfig`. Wi-Fi may still drop under
  campus NAT; if Tailscale disappears, check `journalctl -u tailscaled -b`,
  `journalctl -u NetworkManager -b`, and `tailscale status` / `tailscale
  netcheck`.

## Power and lid behavior

- TLP is enabled. Lid close does **not** suspend:
  `HandleLidSwitch* = "ignore"` for AC, battery, and docked.
- `acpid` handles `button/lid.*`: on close it saves brightness and sets
  `brightness=0` / `bl_power=4`; on open it restores them. A closed lid should
  mean screen off, system still running.
- Battery percentage:

  ```bash
  for b in /sys/class/power_supply/BAT*; do
    printf '%s: %s%% (%s)\n' "${b##*/}" "$(cat "$b/capacity")" "$(cat "$b/status")"
  done
  ```

## Installed tools

Agent CLIs:

- `claude-code`
- `codex`
- `opencode`
- `antigravity-cli`
- `dsh`

Development and shell:

- `git`, `gh`, `curl`, `wget`, `jq`, `yq`, `ripgrep`, `fd`, `fzf`, `tmux`,
  `neovim`
- `nodejs`, `python3`, `uv`, `gcc`, `gnumake`, `pkg-config`
- `direnv`, `nix-direnv`, `programs.nix-ld.enable = true`
- `docker`, `docker-compose`, `docker-buildx`, `bubblewrap`
- `htop`, `btop`, `unzip`, `zip`, `file`, `rsync`, `less`, `psmisc`, `strace`,
  `lsof`, `openssh`

Zsh aliases are written to `/etc/zshrc` by
`programs.zsh.interactiveShellInit`. They exist for interactive zsh sessions,
not non-interactive `ssh host command` invocations. Zsh history/prompt config is
not managed per-user.

## Docker and sandboxing

- Docker daemon is enabled with weekly `autoPrune`.
- `agent-nix` is in the `docker` group; that is effectively root-equivalent on
  this machine. Use Docker/containers and `bubblewrap` as the boundary for
  untrusted agent code. Do not mount the host Docker socket into an untrusted
  container unless required, and do not give untrusted code broad host paths.
- Docker images/layers live in `/var/lib/docker`; `agent-reset` deletes them.

## Common diagnostics

```bash
nixos-version
uname -r
free -h
df -h /
lsblk -f
ip -4 -br addr
systemctl --failed
systemctl status tailscaled NetworkManager docker sshd
journalctl -b -p err
tailscale status
tailscale netcheck
```

Rules for agents working here:

1. Prefer repo edits + `nrs` over imperative system changes.
2. Keep secrets off this machine and out of git.
3. Do not run `agent-reset` unless the user explicitly asks.
4. Use Docker/sandboxing for untrusted or destructive experiments.
5. Do not assume Home Manager files or personal dotfiles exist.
6. Respect the 4 GiB RAM limit when building or running containers.
