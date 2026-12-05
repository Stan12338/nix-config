
{ config, pkgs, inputs, lib, ... }:

{
  imports = [
    inputs.chaotic.nixosModules.default
  ];

  options.base.enable = lib.mkEnableOption "enables base packages";

  config = lib.mkIf config.base.enable {
    nixpkgs.overlays = [
      inputs.chaotic.overlays.default

      (final: prev: {
        epic-games-launcher =
          final.callPackage ../packages/epic-games-launcher.nix {};
      })
    ];

    nix.settings.experimental-features = [
      "nix-command"
      "flakes"
    ];

    environment.systemPackages = with pkgs; [
      git
      vim
      wget
      ghostty
      firefox
      fontconfig
      killall
      ntfs3g
      pkg-config
      brightnessctl
      ddcutil
      gtk3
      gtk4
      gnome-settings-daemon
      playerctl
      gvfs
      vulkan-tools
      vulkan-loader
      gnome-keyring
      xwayland
      nemo-with-extensions
      xclip
      wtype
      libnotify
      jdk21
      usbutils
      cacert
      webkitgtk_4_1
      temurin-bin-21
      temurin-bin-17
      zulu25
      sbctl
    ];

    chaotic.cachyos-eac.enable = true;

    boot.kernelPackages = pkgs.linuxPackages_latest;

    boot.loader.systemd-boot = {
      enable = true;
      configurationLimit = 10;
      extraInstallCommands = ''
        ${pkgs.gnused}/bin/sed -i 's/^default .*/default nixos-*/' /boot/loader/loader.conf
      '';
    };

    specialisation.eac.configuration = {
      boot.kernelPackages = lib.mkForce pkgs.linuxPackages_cachyos-eac-bin;
      boot.loader.systemd-boot.sortKey = "aaa-eac";

      nixpkgs.config.allowUnfreePackages = [
        "epic-games-launcher"
      ];

      environment.systemPackages = with pkgs; [
        epic-games-launcher
      ];

      hardware.nvidia.branch = "stable";
      hardware.nvidia.open = lib.mkForce true;
    };

    boot.loader.efi.canTouchEfiVariables = true;

    # Display manager and desktop
    services.xserver.enable = true;
    services.displayManager.sddm.enable = true;
    services.displayManager.sddm.wayland.enable = true;
    services.desktopManager.plasma6.enable = true;
    services.displayManager.defaultSession = "niri";

    programs.niri.enable = true;

    xdg.menus.enable = true;
    xdg.portal.enable = true;

    environment.etc."xdg/menus/applications.menu".source =
      "${pkgs.kdePackages.plasma-workspace}/etc/xdg/menus/plasma-applications.menu";

    hardware.graphics = {
      enable = true;
      enable32Bit = true;
    };

    systemd.services.nix-daemon.environment.NIX_SSL_CERT_FILE =
      "/etc/ssl/certs/ca-certificates.crt";

    security.polkit.enable = true;
    services.dbus.enable = true;

    programs.zsh.enable = true;
    users.defaultUserShell = pkgs.zsh;

    time.timeZone = "Australia/Brisbane";
    networking.networkmanager.enable = true;

    nixpkgs.config.allowUnfree = true;

    hardware.bluetooth = {
      enable = true;
      powerOnBoot = true;

      settings = {
        General = {
          Experimental = true;
          FastConnectable = true;
        };

        Policy = {
          AutoEnable = true;
        };
      };
    };

    zramSwap.enable = true;

    environment.sessionVariables = {
      NIXOS_OZONE_WL = "1";
    };

    services.xserver.xkb.layout = "us";

    programs.dconf.enable = true;
    programs.mtr.enable = true;

    programs.gnupg.agent = {
      enable = true;
      enableSSHSupport = true;
    };

    services.openssh.enable = true;

    networking.firewall.allowedTCPPortRanges = [
      { from = 1714; to = 1764; }
    ];

    networking.firewall.allowedUDPPortRanges = [
      { from = 1714; to = 1764; }
    ];

    boot.kernelParams = [
      "usbcore.autosuspend=-1"
      "usbhid.jspoll=1"
      "usbhid.quirks=0x0c45:0xfefe:0x08"
    ];

    programs.nix-ld.enable = true;

    programs.nix-ld.libraries = with pkgs; [
      libGL
      vulkan-loader
      libx11
      libxext
      libxcursor
      libxrandr
      libxxf86vm
    ];

    networking.getaddrinfo.precedence = {
      "::ffff:0:0/96" = 100;
    };
  };
}
