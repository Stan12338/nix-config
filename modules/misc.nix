{config, pkgs, inputs, lib, ...}:
let
  resetYunzii = pkgs.writeShellScript "reset-yunzii" ''
    exec > /tmp/reset-yunzii.log 2>&1
    echo "Script triggered at $(date)"
    sleep 1
    SYSFS=$(grep -rl "0c45" /sys/bus/usb/devices/*/idVendor 2>/dev/null | head -1)
    SYSFS=$(dirname "$SYSFS")
    if [ -z "$SYSFS" ] || [ "$SYSFS" = "." ]; then
      echo "Device not found"; exit 1
    fi
    DEVNAME=$(basename "$SYSFS")
    BUS=$(echo "$DEVNAME" | cut -d- -f1)
    PORT=$(echo "$DEVNAME" | cut -d- -f2)
    echo "Cycling bus $BUS port $PORT"
    ${pkgs.uhubctl}/bin/uhubctl -l "$BUS" -p "$PORT" -a cycle -d 1
  '';
in
{
  imports = [];

  options = {
    misc.enable = lib.mkEnableOption "enables misc packages";
  };

  config = lib.mkIf config.misc.enable {
    environment.systemPackages = with pkgs; [
      kdePackages.kate
      btop
      htop
      gedit
      wl-clipboard
      cliphist
      papirus-icon-theme
      kdePackages.qt5compat
      kdePackages.qtmultimedia
      xwayland-satellite
      xdg-desktop-portal-gtk
      xdg-desktop-portal-gnome
      wine
      winetricks
      gsettings-desktop-schemas
      glib
      sops
      age
      uhubctl
      qmk
      via
      theclicker
      libei
      hyprpicker
      inputs.bedrock-on-linux.packages.x86_64-linux.default
    ];

    services.udev.extraRules = ''
      KERNEL=="hidraw*", SUBSYSTEM=="hidraw", MODE="0666"
    '';

    hardware.keyboard.qmk.enable = true;

    # powerManagement.enable = true;

    # services.power-profiles-daemon.enable = false;

    # # powerManagement.powertop.enable = false;
  };
}
