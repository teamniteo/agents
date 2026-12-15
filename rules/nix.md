---
paths:
  - "*.nix"
  - "nix/**/*"
  - "devenv.*"
---

<!-- Managed in https://github.com/teamniteo/agents — edit there, not here.
     If you have project-specific instructions to add, README.md is the best place. -->

# Nix development environment

This project uses Nix for its development environment, either with `nix-shell` or `devenv`. Any bash command using project-specific binaries or dependencies should be prefixed with `nix-shell --run` or `devenv shell --run`, respectively.

## Nix Institute skills

Niteo requires a working [Nix Institute plugin](https://nix.institute/ai-skills) and a signed-in `nix-institute` MCP server. Check that the skills below are available in the current session and use the server's `account` tool to verify sign-in without printing account details.

If either is missing, tell the user once per session what they need to fix.

- If the skills are missing, ask them to enable the plugin through `niteo-agents.homeManagerModules.nix-institute`, rebuild Home Manager and start a new agent session.
- If sign-in is needed, ask them to use the Nix Institute credentials saved in 1Password in the browser sign-in window. In Claude Code, run `/mcp`, select `plugin:nix:nix-institute` and choose Authenticate. In Codex, run `codex mcp login nix-institute` in a terminal. Never ask them to paste credentials into chat.

Use the matching skill for the task.

- `nix:docs` for packages, options, library functions and release notes.
- `nix:flakes` for creating or refactoring flakes.
- `nix:formatting` for formatting and treefmt setup.
- `nix:anti-patterns` for reviews and refactoring. Cite only recipes you could read through the `nix-institute` MCP server.

Check the project's pinned inputs first. For example, run `nix eval --raw --inputs-from . nixpkgs#ripgrep.version` in a flake. For Home Manager and nix-darwin options, inspect the pinned module declarations or the evaluated configuration's options. Use `nix build --dry-run` to check cache availability for the target system.

For release-specific details, consult the matching release's [NixOS and nixpkgs documentation](https://mddocs.nix.center/). For historical package versions, look up the attribute and revision on [NixHub](https://www.nixhub.io/) and verify the version with `nix eval --raw github:NixOS/nixpkgs/<revision>#<attribute>.version`.

## Stable vs Unstable

Always first try to use packages from the stable channel. Always ask user for permission before using unstable packages.