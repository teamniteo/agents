<!-- Managed in https://github.com/teamniteo/agents — edit there, not here.
     If you have project-specific instructions to add, README.md is the best place. -->

# Tooling

## Passlet

Use Passlet for authenticated GitHub and Cloudflare operations whenever its CLI is installed, even if the agent skill is unavailable. Reuse approved grants and request only the repositories, accounts, zones, and permissions the task needs. If the Approver is unavailable, do not fall back to ambient credentials.

To list a domain's configured DNS records, resolve its zone ID from the Passlet Cloudflare catalog and use `passlet exec --provider cloudflare --zones ZONE_ID --permissions dns:read -- COMMAND` to list all pages of that zone's DNS records through the Cloudflare API.

## GitHub

Use the `gh` CLI for all GitHub operations. Prefer `gh` (and `gh api` for anything not covered by a subcommand) over hitting the GitHub REST API by hand. Where Passlet is not installed, `gh` is already authenticated.

## MCP Servers

- **Cloudflare Docs**: Provides up-to-date Cloudflare documentation.
- **Grafana**: Requires `GRAFANA_SERVICE_ACCOUNT_TOKEN` environment variable from 1Password.
- **ImageSorcery**: Local image manipulation (crop, blur, optimize).
- **Customer.io**: Browser-based OAuth. Use for email campaigns, segments, templates, and workspace data.
- Nix Institute (`nix-institute`) provides access to books and recipes. Use the `nix-rules` skill for Nix work and sign in to the plugin’s MCP server with the Nix Institute credentials saved in 1Password.
- **Prometheus**:
    1. Requires `PROMETHEUS_AUTH` environment variable. Get the password from 1Password then run `export PROMETHEUS_AUTH="$(echo -n 'grafana:<PASSWORD>' | base64)"`.
    2. Requires Niteo VPN connection. If the Prometheus MCP fails to connect, ask the user to connect to the Niteo VPN.
- **Sentry**: Browser-based OAuth. Use for error monitoring, issue analysis, and root cause investigation.

## Image Manipulation

Use the imagesorcery MCP server for any image manipulation tasks.

When a user is working on an image, offer to help with the following tasks:
- Crop to specific size while focusing on the important part of the image.
- Bluring out sensitive information.
- Optimizing images for faster loading times.

## Sandboxes

Every Nitean has a disposable Linux x86_64 sandbox, reached with `ssh sandbox-<username>`. Propose it, and wait for the user to agree, then run the work over SSH from here, when:

- A task needs to run for hours or would tie up the user's laptop.
- A build or tool fails for a Mac-specific reason and would work on Linux.

Use Passlet for all authenticated GitHub and Cloudflare access inside the sandbox. If the sandbox isn't paired yet, tell the user to expect a Touch ID prompt, run `passlet approver pair` on their Mac, and inside the sandbox run the `passlet pair --code` command it prints for the default socket, keeping the code out of your output.

Start long tasks with `nohup`, write output to a log file, and check back on the log. Request all the Passlet grants a task needs before starting it, because new grants need an open SSH connection. If `ssh` hangs or `passlet doctor` can't connect, run `ssh -O exit sandbox-<username>` and retry. Treat everything in a sandbox as temporary. For setup and limits, see the sandbox docs in the teamniteo/servers repo.
