---
name: flake-upgrade
description: Update flake inputs with `nix flake update`, then verify the current machine's darwin configuration still builds. Use when the user asks to upgrade, bump, or refresh flake inputs, or runs /flake-upgrade.
allowed-tools: Bash(nix flake update:*), Bash(nix build:*), Bash(nix log:*), Bash(git status:*), Bash(git diff:*), Bash(git checkout:*), Bash(whoami), Bash(scutil --get LocalHostName)
---

# flake-upgrade

Update the flake lock file, then confirm the machine this is running on still builds.

NEVER run a `*-switch` app or `darwin-rebuild switch`. Building only; the user switches manually.

## Steps

1. **Check the tree.** Run `git status --short`. If `flake.lock` already has uncommitted changes, tell the user before continuing.

2. **Update.** Run `nix flake update` from the repo root, then `git diff --stat flake.lock` and summarise which inputs moved.

3. **Pick the target for this machine.** Use `whoami` and `scutil --get LocalHostName`:
   - user `liam.white` -> `macbookpro-docusign-2025`
   - user `liam` -> `macstudio-personal-2023` or `macbookpro-personal-2025`. Match on the hostname, and if it is not obvious, ask the user which one this is.

   Only build this machine's configuration, not the other hosts.

4. **Build.** Run:
   ```
   nix build .#darwinConfigurations.<host>.system --no-link
   ```
   Builds can take a long time. Run it in the background and wait for it rather than letting it time out.

5. **Report.**
   - Success: say which inputs changed and that the build passed. Leave `flake.lock` modified and uncommitted unless the user asks to commit.
   - Failure: find the first failing derivation (`nix log <drv>` for details) and report the root cause, not the cascade of dependent failures. Do not revert `flake.lock` or add overlay fixes unless the user asks. If a fix is wanted, follow the CLAUDE.md rule of a dedicated file in `overlays/` imported in `overlays/default.nix`.

## Notes

- On the DocuSign machine, Go module fetches go through Zscaler (see `overlays/go-proxy.nix`). A `403 Forbidden` from `proxy.golang.org` inside a `*-go-modules` derivation is often transient or a Zscaler issue; retry that package alone before changing config.
