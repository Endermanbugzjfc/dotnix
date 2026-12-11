{ pkgs, pkgs-26_05, inputs, system, ... }: {
  environment.systemPackages = (with pkgs; [
    (osu-lazer-bin.override { nativeWayland = true; })

    prismlauncher
    pkgs-26_05.mindustry-wayland
  ]) ++ [
    inputs.rm-pad.packages.${system}.rm-pad
  ];

  hardware.opentabletdriver.enable = true;
  services.udev.extraRules = ''
    # Optional OpenTabletDriver backend. Uses the same group as 50-uinput.rules.
    KERNEL=="uhid", GROUP="uinput", MODE="0660"
    SUBSYSTEM=="hidraw", KERNELS=="0003:2D1F:FF01.*", GROUP="uinput", MODE="0660"
  '';
  boot.kernelModules = [ "uhid" ];
  users.users.rickastley.extraGroups = [ "uinput" ];

  programs.steam.enable = true;
}
