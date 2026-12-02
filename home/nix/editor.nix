# NvChad

{ pkgs, pkgs-26_05, inputs, ... }: {
  home.packages = (with pkgs; [
    claude-code
  ]) ++ [
    inputs.codex-cli.packages.${pkgs.stdenv.hostPlatform.system}.default
    pkgs-26_05.opencode
  ];

  # config.nixpkgs.overlays = [ inputs.nixche.overlays.neovim-with-lsps ];
  # config.lib.mkLspShell = opt: lsp: pkgs.mkShellNoCC {
  #   packages = [
  #     (pkgs.neovim.withLsps lsp)
  #   ] ++ (opt.packages or []);
  # };
}
