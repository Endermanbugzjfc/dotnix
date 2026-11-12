{ inputs, ... }: {
  nixpkgs.overlays = [
    inputs.nix-monitored.overlays.default
    (final: prev: {
      nix-direnv = prev.nix-direnv.override {
        nix = prev.nix-monitored;
      };
    })
  ];
}
