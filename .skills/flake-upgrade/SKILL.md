---
name: flake-upgrade
description: Refresh flake inputs, fix the current Mac's build with temporary overlays when needed, and test removal of each workaround. Use when the user asks to upgrade, bump, or refresh flake inputs or invokes flake-upgrade.
allowed-tools: Bash(nix flake update:*), Bash(nix build:*), Bash(nix log:*), Bash(git status:*), Bash(git diff:*), Bash(git checkout:*), Bash(whoami), Bash(scutil --get LocalHostName)
---

# flake-upgrade

Build only. Never run a `*-switch` app or `darwin-rebuild switch`. The user activates the configuration manually.

Run Nix builds serially. Wait for the active build to exit, or stop it and confirm it has exited, before starting another build. This applies to system builds, package diagnostics, retries, and overlay removal trials.

1. Run `git status --short` and preserve pre-existing edits. Tell the user before proceeding if `flake.lock` already has uncommitted changes. Run `nix flake update` from the repo root, then `git diff --stat flake.lock`, and summarize the inputs that moved.
2. Run `whoami` and `scutil --get LocalHostName` to select the current machine. For `liam.white`, use `macbookpro-docusign-2025`. For `liam`, match the hostname to `macbookpro-personal-2025`. Stop and report if the machine is not managed by this repository. Only build this machine's configuration.
3. With the existing overlays in place, run `nix build .#darwinConfigurations.<host>.system --no-link`. Run long builds in the background and wait for completion. If the build fails, inspect the first failing derivation with `nix log <drv>`. Retry transient failures. Fix package failures with the smallest necessary overlay change and rebuild until the configuration passes. If an existing workaround causes the failure, fix or remove it during this step. Follow the temporary package fix instructions in `CLAUDE.md`, including the dedicated overlay file and a comment with an observable removal condition.
4. After the first passing build, inspect `overlays/default.nix` and the overlays it imports. Test each temporary workaround separately, including any added in step 3. Identify which hosts use it and what failure it addresses. Temporarily disable one workaround and repeat the system build. Confirm that the affected package is in the build graph and verify the original behavior when the workaround addresses a runtime issue. Permanent package definitions and overlays dedicated to other machines stay in place.
   - If the build passes and the evidence covers the workaround's affected hosts and behavior, keep the removal and delete its file if it has no remaining uses. Use this passing configuration for the next trial.
   - If removing it reintroduces a failure, restore it before the next trial. If a trial is inconclusive because the package or failure condition is outside the current build, restore it and record the reason. Retry transient failures before deciding the outcome.
   - If a later trial reproduces a failure covered by a previously removed workaround, restore that workaround and rerun the current trial in isolation.
5. Verify that the final combined configuration builds. Report changed inputs, any overlays added, each removal trial's outcome, and the final build result. If a blocker prevents a passing build, report the first failing derivation and root cause. Leave the lock file and overlay changes uncommitted unless the user asks to commit.

On the DocuSign machine, Go module fetches go through Zscaler (see `overlays/go-proxy.nix`). Retry a `*-go-modules` derivation that gets `403 Forbidden` from `proxy.golang.org` before changing the configuration.
