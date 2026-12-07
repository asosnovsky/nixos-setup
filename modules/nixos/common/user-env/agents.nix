# Keep coding agent configs under ~/.config instead of ~/.<tool>.
# opencode, goose and herdr already use ~/.config, so they are not listed.
{ config
, lib
, ...
}:
let
  # Moves old ~/.<tool> data into ~/.config once, then links tools that
  # have no setting for their folder.
  migrate = home: ''
    move() {
      local old="${home}/$1" new="${home}/.config/$2"
      if [[ -e "$old" && ! -L "$old" && ! -e "$new" ]]; then
        mkdir -p "$(dirname "$new")"
        mv "$old" "$new"
      fi
    }
    move .claude claude
    move .claude.json claude/.claude.json
    move .codex codex
    move .grok grok
    move .pi pi
    move .commandcode commandcode
    mkdir -p "${home}/.config/commandcode"
    [[ -e "${home}/.commandcode" ]] || ln -s "${home}/.config/commandcode" "${home}/.commandcode"
  '';
in
{
  config = lib.mkIf config.skyg.user.enable {
    environment.sessionVariables = {
      CLAUDE_CONFIG_DIR = "$HOME/.config/claude";
      CODEX_HOME = "$HOME/.config/codex";
      GROK_HOME = "$HOME/.config/grok";
      PI_CODING_AGENT_DIR = "$HOME/.config/pi/agent";
    };

    system.userActivationScripts.skygAgentDirs.text = migrate "$HOME";
    system.activationScripts.skygRootAgentDirs.text = migrate config.users.users.root.home;
  };
}
