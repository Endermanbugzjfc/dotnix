# Network services, web browsers...

{ pkgs, pkgs-protonvpn, inputs, ... }: {
  environment.systemPackages = let
    pvpn = pkgs.writeShellScriptBin "pvpn" ''
      # Auto VPN reconnection.
      [[ "$#" != "1" ]] && echo "Enter one city name or - to disconnect" && exit 1

      [[ "$1" == "-" ]] && (protonvpn disconnect; exit)

      if [[ $(timeout 3s protonvpn status | grep -i disconnected) ]]; then
        protonvpn connect --city "$1"
      else

        [[ ! $(nmcli g | grep -qi disconnected) ]] && nmtui

        protonvpn disconnect
        $0 "$@"
      fi
    '';
    pvpn-prompt = pkgs.writeShellScriptBin "pvpn-prompt" ''
      bash -c 'read -e -i "pvpn Sydney & disown" -p "$ " cmd && eval "$cmd"; exec bash';
    '';
  in (with pkgs; [
    unixtools.ifconfig
    openvpn
    sshfs

    rustdesk-flutter
  ]) ++ [
    pvpn
    pvpn-prompt
  ];

  imports = let
    vpn = moduleArgs: import "${inputs.nixpkgs-protonvpn}/nixos/modules/programs/proton-vpn.nix" (moduleArgs // {
      pkgs = pkgs-protonvpn;
    });
  in [
    vpn
  ];

  programs.proton-vpn = {
    cli.enable = true;
    gui.enable = true;
    protonProtocols.enable = true;
    splitTunneling.enable = false;
  };

  programs.virt-manager.enable = true;
  users.users.rickastley.extraGroups = [ "libvirt" ];

  lazy-services = [
    "sshd"
    # "rustdesk-server"
  ];

  # Enable networking
  networking.networkmanager = {
    enable = true;
    plugins = with pkgs; [ networkmanager-openvpn ];
  };
  # Conflicts with NetworkManager:
  # networking.wireless.enable = true;  # Enables wireless support via wpa_supplicant.

  # Install firefox.
  programs.firefox.enable = true;

  programs.wireshark.enable = true;

  # Configure network proxy if necessary
  # networking.proxy.default = "http://user:password@proxy:port/";
  # networking.proxy.noProxy = "127.0.0.1,localhost,internal.domain";

  hardware.bluetooth = {
    enable = true;
    powerOnBoot = false;
  };
}
