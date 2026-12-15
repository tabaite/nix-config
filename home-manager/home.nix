# This is your home-manager configuration file
# Use this to configure your home environment (it replaces ~/.config/nixpkgs/home.nix)
{
  inputs,
  lib,
  config,
  pkgs,
  ...
}:
{
  # You can import other home-manager modules here
  imports = [
    # If you want to use modules your own flake exports (from modules/home-manager):
    # inputs.self.homeManagerModules.example

    # Or modules exported from other flakes (such as nix-colors):
    # inputs.nix-colors.homeManagerModules.default
  ];

  nixpkgs = {
    # You can add overlays here
    overlays = [
      # Add overlays your own flake exports (from overlays and pkgs dir):
      inputs.self.overlays.additions
      inputs.self.overlays.modifications
      inputs.self.overlays.unstable-packages

      # You can also add overlays exported from other flakes:
      # neovim-nightly-overlay.overlays.default

      # Or define it inline, for example:
      # (final: prev: {
      #   hi = final.hello.overrideAttrs (oldAttrs: {
      #     patches = [ ./change-hello-to-hi.patch ];
      #   });
      # })
    ];
    # Configure your nixpkgs instance
    config = {
      # Disable if you don't want unfree packages
      allowUnfree = true;
    };
  };

  catppuccin = {
    autoEnable = true;
    accent = "rosewater";
    flavor = "mocha";
    cursors = {
      enable = true;
      accent = "rosewater";
    };
  };

  # TODO: Set your username
  home = {
    backupFileExtension = "old";
    username = "minh";
    homeDirectory = "/home/minh";
    pointerCursor = {
      enable = true;
      size = 24;
      name = "catppuccin-mocha-rosewater-cursors";
      package = pkgs.catppuccin-cursors.mochaRosewater;
    };
  };

  # Add stuff for your user as you see fit:
  # programs.neovim.enable = true;
  # home.packages = with pkgs; [ steam ];

  # Enable home-manager and git
  programs.home-manager.enable = true;
  programs.git = {
    enable = true;
    settings = {
      user = {
        email = "minhn628@pm.me";
        name = "tabaite";
      };
    };
  };
  programs.fish = {
    enable = true;
    shellAliases = {
      nrs = "sudo nixos-rebuild switch --log-format internal-json --flake .#nixos |& nom --json";
    };
  };

  dconf = {
    enable = true;
    settings = {
      "org/gnome/desktop/interface" = {
        color-scheme = "prefer-dark";
      };
    };
  };

  gtk = {
    enable = true;
    colorScheme = "dark";
  };

  # config my stuff :3
  # wow, this sucks:
  # get extensions for:
  # zig (zls)
  # R (install languageserver)
  # html (superhtml)
  # racket (raco fmt, language server)
  # codelldb (debug)
  xdg.configFile."gram/themes".source = ./gram/themes;
  xdg.configFile."gram/icon_themes".source = ./gram/icon_themes;
  xdg.configFile."gram/icons".source = ./gram/icons;
  xdg.configFile."gram/settings.jsonc".source = ./gram/settings.jsonc;
  xdg.configFile."niri/config.kdl".source = ./niri/config.kdl;
  xdg.configFile."waybar".source = ./waybar;
  xdg.configFile."ghostty/config".source = ./ghostty/config;
  xdg.configFile."fuzzel/fuzzel.ini".source = ./fuzzel/fuzzel.ini;
  xdg.configFile."helix".source = ./helix;

  xdg.configFile."gtk-3.0/gtk.css".source = ./gtk-3.0/gtk.css;
  xdg.configFile."gtk-4.0/gtk.css".source = ./gtk-4.0/gtk.css;
  xdg.configFile."fish".source = ./fish;
  xdg.configFile."starship.toml".source = ./starship/catppuccin-powerline.toml;

  # https://nixos.wiki/wiki/FAQ/When_do_I_update_stateVersion
  home.stateVersion = "25.11";
}
