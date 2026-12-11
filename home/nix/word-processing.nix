# Plover, Obsidian Notes, WPS, OnlyOffice
{ pkgs, pkgs-25_05, inputs, system, ... }: {
  imports = [
    inputs.plover.homeManagerModules.plover
  ];

  home.packages = with pkgs; [
    affine
    obsidian

    wpsoffice
    xournalpp
    pkgs-25_05.citrix_workspace

    krita

    poppler-utils
  ];
  wayland.windowManager.hyprland.settings.bind = [
    "$mainMod, B, exec, obsidian eval code='app.plugins.plugins[\"tray\"].showWindows()'"
  ];

  programs.onlyoffice.enable = true;
  programs.foliate = {
    enable = true;
  };

  programs.plover.enable = true;
  programs.plover.package = inputs.plover.packages.${system}.plover.withPlugins (ps: with ps; [
  ]);
}
