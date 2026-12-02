{ pkgs, ... }:
{
  # This machine has the repo at ~/nixos-setup: link to it so edits to
  # configs/ apply without a rebuild.
  skyg.configLinks.live = true;

  skyg.configLinks.links = {
    # Extra zsh functions, sourced by configs/shared/zsh/zshrc.
    zsh-host = {
      source = "fwbook/zsh";
      target = ".config/zsh";
    };
    # Default apps. Read-only so apps (e.g. Slack) cannot make themselves
    # the default handler; edit configs/fwbook/mimeapps.list and rebuild.
    mimeapps = {
      source = "fwbook/mimeapps.list";
      target = ".config/mimeapps.list";
      baked = true;
    };
    mimeapps-legacy = {
      source = "fwbook/mimeapps.list";
      target = ".local/share/applications/mimeapps.list";
      baked = true;
    };
  };

  # Noctalia reads /etc/xdg/noctalia/*.toml. This source list replaces its
  # defaults, so the two standard ones are repeated. Settings saved in the app
  # (~/.local/state/noctalia/settings.toml) win over this file.
  environment.etc."xdg/noctalia/plugins.toml".text = ''
    [plugins]
    enabled = [ "noctalia/notes", "noctalia/mpvpaper", "skygqts/pods" ]

    [[plugins.source]]
    name = "official"
    kind = "git"
    location = "https://github.com/noctalia-dev/official-plugins"

    [[plugins.source]]
    name = "community"
    kind = "git"
    location = "https://github.com/noctalia-dev/community-plugins"

    [[plugins.source]]
    name = "skygqts"
    kind = "path"
    location = "${pkgs.skygqts}/share/skygqts/noctalia-plugins"
  '';
}
