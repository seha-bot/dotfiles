{
  pkgs,
  lib,
  user,
  ...
}:

{
  imports = [
    ./hardware-configuration.nix
  ];

  boot = {
    loader = {
      efi.canTouchEfiVariables = true;
      grub = {
        efiSupport = true;
        device = "nodev";
      };
    };
    kernelPackages = pkgs.linuxPackages_latest;
    zswap.enable = true;
  };

  swapDevices = [
    {
      device = "/swapfile";
      size = 8 * 1024; # 8GB
    }
  ];

  users.users."${user}" = {
    isNormalUser = true;
    extraGroups = [
      "wheel"
      "networkmanager"
    ];
    shell = pkgs.fish;
  };

  security = {
    doas.enable = true;
    sudo.enable = false;
    doas.extraRules = [
      {
        users = [ "seha" ];
        persist = true;
      }
    ];
  };

  networking = {
    networkmanager = {
      enable = true;
      dns = "none";
    };
    hostName = "ol-reliable";
    nameservers = [
      "8.8.8.8"
      "1.1.1.1"
      "8.8.4.4"
      "1.0.0.1"
    ];
  };

  services = {
    automatic-timezoned.enable = true;
    blueman.enable = true;
    udisks2.enable = true;

    kmonad = {
      enable = true;
      keyboards.ergonomic = {
        device = "/dev/input/by-id/usb-ITE_Tech._Inc._ITE_Device_8176_-event-kbd";
        defcfg = {
          enable = true;
          fallthrough = true;
        };
        config = ''
          (defsrc
            esc
            caps
            lsft
            lctl lalt
          )

          (defalias
            cesc (tap-hold-next 150 esc lsft)
          )

          (deflayer base
            caps
            @cesc
            XX
            lalt lctl
          )
        '';
      };
    };

    openssh.enable = true;

    # TODO: wait for https://github.com/NixOS/nixos-hardware/pull/1630
    tlp.enable = false;
    tuned.enable = true;
  };

  hardware.bluetooth = {
    enable = true;
    powerOnBoot = false;
    # Shows battery charge of connected devices
    # on supported bluetooth adapters.
    settings.General.Experimental = true;
  };

  hardware.graphics.enable = true;
  hardware.steam-hardware.enable = true;

  programs = {
    bash.enable = false;
    fish.enable = true;
    nano.enable = false;
    niri = {
      enable = true;
      useNautilus = false;
    };
  };

  # TODO: this should be configured per user and per hostname
  nixpkgs.config.allowUnfreePredicate =
    pkg:
    builtins.elem (lib.getName pkg) [
      "intellij-idea"
      "nvidia-settings"
      "nvidia-x11"
      "obsidian"
      "stremio-linux-shell"
    ];

  fonts.packages = [
    pkgs.nerd-fonts.dejavu-sans-mono
    pkgs.noto-fonts
  ];

  system.stateVersion = "26.05";
}
