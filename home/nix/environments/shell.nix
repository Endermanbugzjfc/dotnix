{ config, lib, pkgs, ... }: {
  options.subcommands = with lib; let
    opts = { name, ... }: {
      options = {
        name = mkOption {
          type = with types; str;
          default = name;
        };

        # Note: reserved for forward compatibility.
      };
    };
  in mkOption {
    type = with types; attrsOf (submodule opts);
  };
} // { config = {
  home.packages = let
    ps = with pkgs; [
      entr # Re-run command when file changes.
      mv-swap
      file  # Linux `file` command (filetype checker).
      ascii
      less
    ];
    ps-locked = [
    ];
    mv-swap = pkgs.writeShellScriptBin "mv-swap" ''
      [ "$#" != "2" ] && echo "Please enter exactly two paths" && exit 1
      path_one="$1"
      path_two="$2"
      [ ! -e "$path_one" ] && echo "Path #1 does not exist" && exit 1
      [ ! -e "$path_two" ] && echo "Path #2 does not exist" && exit 1

      path_one_safe="''${path_one%/}"
      shunt="$path_one_safe.tmp"
      [ -e "$shunt" ] && echo "Temporary path occupied: $shunt" && exit 1

      mv "$path_one" "$shunt"
      mv "$path_two" "$path_one"
      mv "$shunt" "$path_two"
    '';
  in ps ++ ps-locked;

  home.shell = {
    enableNushellIntegration = true;
    enableBashIntegration = true;
  };
  programs.nushell = {
    enable = true;

    loadSessionVariables = true;
    settings.edit_mode = "vi";
    settings.history.file_format = "sqlite";
    settings.history.isolation = true;
    settings.history.sync_on_enter = true;
    settings.keybindings = let
      fg = {
        name = "fg_on_ctrl";
        modifier = "control";
        keycode = "char_z";
        mode = [ "vi_insert" "vi_normal" "emacs" ];
        event = {
          send = "executehostcommand";
          cmd =  "job unfreeze | ignore";
        };
      };

      backspaceAlwaysDelete = {
        name = "backspace_always_delete";
        modifier = "none";
        keycode = "backspace";
        mode = "vi_normal";
        event = {
          edit = "backspace";
        };
      };

      keybindings = [
        fg
        backspaceAlwaysDelete
      ];
    in lib.hm.nushell.mkNushellInline
      "(config default).keybindings ++ ${lib.hm.nushell.toNushell { } keybindings}";
    shellAliases = {
      please = "sudo";
      fg = "job unfreeze";
      f = "job list";
      e = "enter";
      ssh = "kitty +kitten ssh";
    } // (let
      isTty = "[ \"$XDG_SESSION_TYPE\" == \"tty\" ]";
    in {
      h = "bash -c '${isTty} && start-hyprland'";
      k = "bash -c '${isTty} && startplasma-wayland'";
    });
    loginFile.text = "h";
    configFile.text = let
      main = ''
        use std/dirs # Replacement for pushd, popd
        use std/dirs shells-aliases *

        ln -sf /run/user/1000 ~/Run

        # Actualise link:
        def aln [symlink: path] {
          let real = (readlink -f $symlink)
          mv $symlink $".($symlink)"
          cat $real o> $symlink
        }

        # Run a disowned Bash command and quit the current Nushell session.
        def disownq [...bash_cmd: string] {
          let bash_cmd = $bash_cmd | str join " "
          job spawn { bash -c ($bash_cmd + " & disown") }
          sleep 0.2sec
          exit
          exit
        }
        ${lib.concatStringsSep "\n" subcommand-listers}
      '';
      cfg = config.subcommands;
      subcommand-listers = lib.mapAttrsToList (name': opts: ''
        def ${opts.name} [] {
          help commands | where name starts-with ${opts.name}
        }
      '') cfg;
    in main;
      # let chrome_open = "~/Run/feat/chrome-open"
      # mkdir $chrome_open
      # job spawn { job spawn { glob $"($chrome_open)/*" | str join "\n" | entr -r "google-chrome-stable " } }

    # programs.neovim.defaultEditor not working for some reason, retry in future:
    environmentVariables.EDITOR = "nvim";
  };
  programs.bat.enable = true;
  programs.yazi = {
    enable = true;
    shellWrapperName = "y";

    enableBashIntegration = true;
    enableNushellIntegration = true;
  };
  programs.starship = {
    enable = true;
    enableBashIntegration = true;
    enableNushellIntegration = true;
  };
  programs.jq.enable = true;
  programs.zoxide = {
    enable = true;
    enableBashIntegration = true;
    enableNushellIntegration = true;
  };
  programs.direnv = {
    enable = true;
    enableBashIntegration = true;
    enableNushellIntegration = true;
  };
  programs.direnv.nix-direnv.enable = true;
}; }
