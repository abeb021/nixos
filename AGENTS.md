# Agent instructions

Check the machine you are running on before assuming system details.

- If `hostname` is `agent`: read `hosts/agent/AGENT.md` first. This is the
  disposable headless agent box. Read it before changing system state or running
  untrusted commands.
- If `hostname` is `nixos`: this is the main workstation. Do not apply
  agent-box assumptions (system packages, Home Manager, disky layout) here.

Human-facing repository overview: `TUTORIAL.md`.
