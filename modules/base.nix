{config, pkgs, inputs, lib, ...}:

{
  imports = [
    inputs.chaotic.nixosModules.default
  ];
  options = {
    base.enable = lib.mkEnableOption "enables base packages";
  };



  config = lib.mkIf config.base.enable {
    nixpkgs.overlays = [
      inputs.chaotic.overlays.default
    ];
    nix.settings.experimental-features = ["nix-command" "flakes" ];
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
      systemd-boot-cachyos-signed

    ];
    chaotic.cachyos-eac.enable = true;
    specialisation.eac.configuration = {
      boot.kernelPackages = lib.mkForce pkgs.linuxPackages_cachyos-eac-bin;

      nixpkgs.config.allowUnfreePackages = [
        "epic-games-launcher"
      ];

      environment.systemPackages = with pkgs; [
        epic-games-launcher
      ];

      hardware.nvidia.branch = "stable";
      hardware.nvidia.open = lib.mkForce true;
    };
    system.activationScripts.cachyosEacBoot.text = ''
      set -eu

      eac_system="/nix/var/nix/profiles/system/specialisation/eac"
      boot_dir="/boot"

      echo "Updating CachyOS EAC boot files..."

      # Never accidentally write boot files to the root filesystem.
      if ! mountpoint -q "$boot_dir"; then
        echo "ERROR: /boot is not mounted; skipping EAC boot update."
        exit 1
      fi

      # Make sure the new specialisation actually contains everything.
      for file in kernel initrd init; do
        if [ ! -e "$eac_system/$file" ]; then
          echo "ERROR: Missing EAC specialisation file: $eac_system/$file"
          exit 1
        fi
      done

      install -d -m 0755 \
        "$boot_dir/EFI/cachyos-eac" \
        "$boot_dir/loader/entries"

      # Copy the original CachyOS-signed kernel and initrd unchanged.
      install -m 0644 "$eac_system/kernel" \
        "$boot_dir/EFI/cachyos-eac/vmlinuz.new"
      mv -f "$boot_dir/EFI/cachyos-eac/vmlinuz.new" \
        "$boot_dir/EFI/cachyos-eac/vmlinuz"

      install -m 0644 "$eac_system/initrd" \
        "$boot_dir/EFI/cachyos-eac/initrd.new"
      mv -f "$boot_dir/EFI/cachyos-eac/initrd.new" \
        "$boot_dir/EFI/cachyos-eac/initrd"

      # Keep the init path stable across NixOS generations.
      cat > "$boot_dir/loader/entries/cachyos-eac.conf.new" <<EOF
      title CachyOS EAC (NixOS)
      linux /EFI/cachyos-eac/vmlinuz
      initrd /EFI/cachyos-eac/initrd
      options init=/nix/var/nix/profiles/system/specialisation/eac/init ${lib.concatStringsSep " " config.specialisation.eac.configuration.boot.kernelParams}
      EOF

      mv -f "$boot_dir/loader/entries/cachyos-eac.conf.new" \
        "$boot_dir/loader/entries/cachyos-eac.conf"

      echo "CachyOS EAC boot files updated successfully."
    '';
    services.xserver.enable = true;
    services.displayManager.sddm.enable = true;
    boot.lanzaboote = {
      enable=true;
      pkiBundle="/var/lib/sbctl";
    };
    boot.loader.systemd-boot = {
      edk2-uefi-shell.enable = true;
      extraEntries = {
        "cachyos.conf" = ''
          title CachyOS (Fortnite EAC)
          efi /EFI/edk2-uefi-shell/shellx64.efi
          options -nointerrupt -nomap -noversion -exit "HD(Part,GPT,a039445f-c64c-4529-b5fd-283b2ddddcbb)/\EFI\systemd\systemd-bootx64.efi"
        '';
      };
    };
    boot.loader.systemd-boot.configurationLimit = 10;



    services.displayManager.sddm.wayland.enable = true;
    services.desktopManager.plasma6.enable = true;

    services.displayManager.defaultSession = "niri";
    systemd.services.nix-daemon.environment.NIX_SSL_CERT_FILE = "/etc/ssl/certs/ca-certificates.crt";


    # programs.hyprland = {
    #   enable = true;
    #   xwayland.enable = true;
    #   package = inputs.hyprland.packages.${pkgs.stdenv.hostPlatform.system}.hyprland;
    #   portalPackage = inputs.hyprland.packages.${pkgs.stdenv.hostPlatform.system}.xdg-desktop-portal-hyprland;

    # };
    programs.niri = { enable = true; };
    xdg.menus.enable = true;
    xdg.portal = { enable = true; };
    hardware.graphics = { enable = true; enable32Bit = true; };
    programs.zsh.enable = true;
    users.defaultUserShell = pkgs.zsh;
    time.timeZone = "Australia/Brisbane";
    networking.networkmanager.enable = true;
    boot.kernelPackages = pkgs.linuxPackages_latest;
    environment.etc."xdg/menus/applications.menu".source = "${pkgs.kdePackages.plasma-workspace}/etc/xdg/menus/plasma-applications.menu";
    security.polkit.enable = true;
    services.dbus.enable = true;
    boot.loader.systemd-boot.enable = lib.mkForce false;
    boot.loader.efi.canTouchEfiVariables = true;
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
    # services.xserver.xkb.options = "eurosign:e,caps:escape";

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
