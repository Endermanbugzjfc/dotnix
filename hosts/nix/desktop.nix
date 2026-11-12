# Desktop experience.

{ lib, pkgs, ... }: {

  imports = [
    ../common/features/enable-hyprland.nix
  ];

  environment.systemPackages = with pkgs; [
    activate-linux
    nwg-look
    ghostscript
  ];
  fonts.packages = with pkgs; [
    font-awesome
    nerd-fonts.noto
    source-han-sans
  ];
  fonts.enableGhostscriptFonts = true;

  # systemd.sleep.extraConfig = ''
  #     AllowHybridSleep=no
  #     AllowSuspendThenHibernate=yes
  #     HibernateDelaySec=30m
  #     SuspendState=mem
  #   ''; # TODO: variable hibnerate delay based on power supply mode.
  services.logind = {
  };
  services.logind.settings.Login = {
    HandleLidSwitch = "suspend-then-hibernate";
    HandleLidSwitchExternalPower = "suspend-then-hibernate";
    HandleLidSwitchDocked = "suspend-then-hibernate";
    LidSwitchIgnoreInhibited = "no";

    RuntimeDirectorySize = "14G"; # TODO: move to fs module
    HandlePowerKey = "ignore";
    HandlePowerKeyLongPress = "poweroff";
  };

  # Enable the KDE Plasma Desktop Environment.
  services.desktopManager.plasma6.enable = true;
  services.displayManager.sddm = {
    enable = false;
    settings = {
      General = {
        DefaultSession = "hyprland.desktop";
        DisplayServer = "wayland";
        GreeterEnvironment = "QT_WAYLAND_SHELL_INTEGRATION=layer-shell";
        HaltCommand = "/run/current-system/systemd/bin/systemctl poweroff";
        Numlock = "none";
        RebootCommand = "/run/current-system/systemd/bin/systemctl reboot";
      };
      Theme = {
        Current = "breeze";
        CursorSize = "24";
        CursorTheme = "breeze_cursors";
        FacesDir = "/run/current-system/sw/share/sddm/faces";
        ThemeDir = "/run/current-system/sw/share/sddm/themes";
      };
    };
  };
  services.getty = {
    # autologinUser = "rickastley";
    autologinOnce = lib.mkForce false;
    # autologin = lib.mkForce false;
  };
  users.groups.nopasswdlogin.members = [ "rickastley" ];
  security.polkit.enable = true;

  # Enable sound with pipewire.
  services.pulseaudio.enable = false;
  security.rtkit.enable = true;
  services.pipewire = {
    enable = true;
    alsa.enable = true;
    alsa.support32Bit = true;
    pulse.enable = true;
    # If you want to use JACK applications, uncomment this
    #jack.enable = true;

    # use the example session manager (no others are packaged yet so this is enabled by default,
    # no need to redefine it in your config for now)
    #media-session.enable = true;
  };

  # Enable touchpad support (enabled default in most desktopManager).
  # services.xserver.libinput.enable = true;

  # Enable the X11 windowing system.
  # You can disable this if you're only using the Wayland session.
  # Configure keymap in X11
  services.xserver.xkb = {
    layout = "au";
    variant = "";
  };
}
