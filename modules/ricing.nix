
{ config, pkgs, inputs, lib, ... }:

{
  imports = [
  ];
  options = {
    ricing.enable = lib.mkEnableOption "enables ricing packages";
  };



  config = lib.mkIf config.ricing.enable {
    environment.systemPackages = with pkgs; [
      cmatrix
      cava
      pfetch
      rofi
      awww
      fastfetch
      tty-clock
      matugen
      inputs.quickshell.packages.${pkgs.system}.default
      peaclock

      adw-gtk3
    ];
    # programs.mango.enable = true;
  };


}
