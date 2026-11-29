# Variables de session + dirs XDG. Le shell (.zshrc/.bashrc) reste géré par stow.
{ ... }:

{
  xdg = {
    enable = true;
    userDirs.enable = true;
  };

  home.sessionVariables = {
    EDITOR = "nvim";
    TERMINAL = "alacritty";
    BROWSER = "brave-browser";
    NIXOS_OZONE_WL = "1";
  };
}
