# This is your system's configuration file.
# Use this to configure your system environment (it replaces /etc/nixos/configuration.nix)
{
  inputs,
  lib,
  config,
  pkgs,
  ...
}:
{
  # You can import other NixOS modules here
  imports = [
    # If you want to use modules your own flake exports (from modules/nixos):
    # inputs.self.nixosModules.example

    # Or modules from other flakes (such as nixos-hardware):
    # inputs.hardware.nixosModules.common-cpu-amd
    # inputs.hardware.nixosModules.common-ssd

    # You can also split up your configuration and import pieces of it here:
    # ./users.nix

    # Import your generated (nixos-generate-config) hardware configuration
    ./hardware-configuration.nix
    inputs.home-manager.nixosModules.home-manager
  ];

  catppuccin = {
    autoEnable = true;
    flavor = "mocha";
    accent = "rosewater";
  };

  # FUCK
  hardware.enableAllFirmware = true;
  hardware.enableRedistributableFirmware = true;
  hardware.firmware = with pkgs; [
    sof-firmware
    linux-firmware
  ];
  hardware.bluetooth = {
    enable = true;
    powerOnBoot = true;
    # may be unnecessary..?
    # settings = {
    #   General = {
    #     Enable = "Source,Sink,Media,Socket";
    #  };
    # };
  };

  # Use the systemd-boot EFI boot loader.
  boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;

  # Use latest kernel.
  boot.kernelPackages = pkgs.linuxPackages_latest;

  # Enable networking
  networking.networkmanager.enable = true;
  # FUCK YOU
  systemd.services.NetworkManager-wait-online.enable = true;
  networking.hostName = "mix";

  time.timeZone = "America/Toronto";
  i18n.defaultLocale = "en_CA.UTF-8";

  services.xserver.xkb = {
    layout = "us";
    variant = "";
  };
  services.tuned.enable = true;
  services.blueman.enable = true;
  security.rtkit.enable = true;

  services.pipewire = {
    enable = true; # may already be enabled
    alsa.enable = true;
    alsa.support32Bit = true;
    pulse.enable = true;
    jack.enable = true; # might not be useful but what the hell sure
  };

  services.flatpak = {
    enable = true;
    packages = [
      {
        appId = "dev.vencord.Vesktop";
        origin = "flathub";
      }
    ];
  };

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

  nix = {
    # why did no one tell me this...
    optimise = {
      automatic = true;
      persistent = true;
      dates = [ "daily" ];
    };
    settings = {
      auto-optimise-store = true;
      # Enable flakes and new 'nix' command
      experimental-features = ["flakes" "nix-command"];
      # Opinionated: disable global registry
      flake-registry = "";
    };
    # Opinionated: disable channels
    channel.enable = false;
  };

  users.users = {
    minh = {
      # You can set an initial password for your user.
      # If you do, you can skip setting a root password by passing '--no-root-passwd' to nixos-install.
      # Be sure to change it (using passwd) after rebooting!
      # initialPassword = "correcthorsebatterystaple";
      isNormalUser = true;
      description = "IT'S ME";
      extraGroups = [
        "networkmanager"
        "wheel"
      ];
    };
  };

  # List packages installed in system profile.
  # You can use https://search.nixos.org/ to find more packages (and options).
  # we can't install any packages until we deal with wifi :/
  environment.systemPackages =
    (with pkgs; [
      vim # Do not forget to add an editor to edit configuration.nix! The Nano editor is also installed by default.
      helix
      stow
      git
      wget

      # dude idk
      nil

      blender

      glibc
      gcc
      llvmPackages_latest.lldb
      llvmPackages_latest.libllvm
      llvmPackages_latest.libcxx
      llvmPackages_latest.clang
      llvmPackages_latest.clang-tools
      meson
      ninja

      R

      superhtml

      zig
      zls

      (
        with inputs.fenix.packages.${system};
        combine [
          latest.toolchain
          targets.wasm32-wasip2.latest.rust-std
        ]
      )

      krita

      racket

      wl-clipboard
      wl-clip-persist
      cliphist

      nautilus

      fastfetch

      # !! MAINTAINERLESS !!
      networkmanagerapplet
      blueman

      kdePackages.okular
      watchexec

      xwayland-satellite

      gnome-clocks

      pavucontrol

      qalculate-gtk

      brightnessctl

      (tetrio-desktop.override{ withTetrioPlus = true; })

      ast-grep
  
      unzip

      just

      mpv
      swaylock
      swaybg
      fish
      starship
      fuzzel
      ghostty
      waybar
      inputs.helium.packages.${pkgs.system}.default
      inputs.home-manager.packages.${pkgs.system}.default
      libreoffice
      kanri
      nix-output-monitor
    ])
    ++ (with inputs.nixpkgs-unstable.legacyPackages.${pkgs.system}; [
      proton-vpn
      ani-cli
      yt-dlp
      deno
      gram
      mission-center
    ]);

  fonts.packages = with pkgs; [
    lilex
    nerd-fonts.lilex
    twemoji-color-font
    noto-fonts
    noto-fonts-cjk-sans
    noto-fonts-color-emoji
    liberation_ttf
    fira-code
    fira-code-symbols
    mplus-outline-fonts.githubRelease
    dina-font
    proggyfonts
  ];

  # wow this really needs to be refactored
  environment.etc."backgrounds/background.png".source = ../background.png;
  environment.etc."catppuccin/mocha.css".source = ../mocha.css;
  environment.etc."timezone".text = config.time.timeZone;

  # whoops
  programs.nix-ld.enable = true;

  programs.steam.enable = true;
  programs.gamemode.enable = true;

  programs.ssh.hosts = {
    tiramisu = {
      order = 1;
      User = "m228nguy";
      HostName = "tiramisu.csclub.uwaterloo.ca";
    };
    powernap = {
      order = 2;
      User = "m228nguy";
      HostName = "powernap.csclub.uwaterloo.ca";
    };
    hfcs = {
      order = 3;
      User = "m228nguy";
      HostName = "hfcs.csclub.uwaterloo.ca";
    };
    cs = {
      order = 4;
      User = "m228nguy";
      HostName = "cs.csclub.uwaterloo.ca";
    };
  };

  # AAAA
  programs.niri = {
    enable = true;
    package = inputs.nixpkgs-unstable.legacyPackages.${pkgs.stdenv.hostPlatform.system}.niri;
  };

  home-manager = {
    extraSpecialArgs = { inherit inputs; };
    users = {
      minh.imports = [
        ../home-manager/home.nix
        inputs.catppuccin.homeModules.catppuccin
      ];
    };
  };

  # https://nixos.wiki/wiki/FAQ/When_do_I_update_stateVersion
  system.stateVersion = "25.11";
}
