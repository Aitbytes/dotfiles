# GTK/Qt theming + applications par défaut sous KDE.
{ pkgs, ... }:

{
  gtk = {
    enable = true;
    theme = { name = "Graphite-Dark"; package = pkgs.graphite-gtk-theme; };
    iconTheme = { name = "Papirus-Dark"; package = pkgs.papirus-icon-theme; };
    font.name = "Noto Sans 10";
    gtk3.extraConfig.Settings = "gtk-application-prefer-dark-theme=1";
    gtk4.extraConfig.Settings = "gtk-application-prefer-dark-theme=1";
  };

  qt = {
    enable = true;
    platformTheme.name = "kde";
  };

  xdg.mimeApps = {
    enable = true;
    defaultApplications = {
      "text/html" = "brave-browser.desktop";
      "x-scheme-handler/http" = "brave-browser.desktop";
      "x-scheme-handler/https" = "brave-browser.desktop";
    };
  };
}
