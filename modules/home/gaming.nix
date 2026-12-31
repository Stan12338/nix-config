{config, pkgs, inputs, lib,  ...}:

{
  options = {
    gaming.enable = lib.mkEnableOption "enables gaming configs and packages";
  };

  config = lib.mkIf config.gaming.enable {
    home.packages = with pkgs; [
      steam
      protonup-qt
      prismlauncher
      steam-run

    ];

    home.sessionVariables = {
      VKD3D_DISABLE_EXTENSIONS = "VK_NV_raw_access_chains";
    };

  };
}
