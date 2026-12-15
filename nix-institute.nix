nix-skills:
{
  config,
  lib,
  options,
  pkgs,
  ...
}:
let
  source = "${nix-skills}/plugins/nix";
  manifest = lib.importJSON "${source}/.claude-plugin/plugin.json";

  # Upstream only ships Claude metadata.
  codexPlugin = pkgs.runCommand "nix-skills-${manifest.version}" { } ''
    mkdir -p "$out/.agents/plugins" "$out/.codex-plugin"
    cp -R ${source}/{skills,.mcp.json} "$out/"
    cat > "$out/.codex-plugin/plugin.json" <<'EOF'
    ${builtins.toJSON (
      manifest
      // {
        skills = "./skills/";
        mcpServers = "./.mcp.json";
      }
    )}
    EOF
    cat > "$out/.agents/plugins/marketplace.json" <<'EOF'
    {
      "name": "nix",
      "interface": { "displayName": "Nixcademy" },
      "plugins": [{
        "name": "nix",
        "source": { "source": "local", "path": "." },
        "category": "Developer Tools"
      }]
    }
    EOF
  '';
in
{
  programs.claude-code.plugins = lib.mkIf config.programs.claude-code.enable (
    if options.programs.claude-code.plugins.type.check { nix = source; } then
      { nix = source; }
    else
      [ source ]
  );

  programs.codex.settings = lib.mkIf config.programs.codex.enable {
    marketplaces.nix = {
      source_type = "local";
      source = toString codexPlugin;
    };
    plugins."nix@nix".enabled = true;
  };

  # Codex skips symlinked version directories and skill files during discovery.
  home.activation.codexNixSkills = lib.mkIf config.programs.codex.enable (
    lib.hm.dag.entryAfter [ "linkGeneration" ] ''
      cache="${config.home.homeDirectory}/.codex/plugins/cache/nix/nix/${manifest.version}"
      run mkdir -p "$cache"
      run ${pkgs.rsync}/bin/rsync -rc --chmod=u+w ${codexPlugin}/ "$cache/"
    ''
  );
}
