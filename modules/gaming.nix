
{ config, pkgs, inputs, lib, ... }:

{
  imports = [
    inputs.chaotic.nixosModules.default
    inputs.vice.nixosModules.default
  ];

  options.gaming.enable = lib.mkEnableOption "enables gaming packages";

  config = lib.mkIf config.gaming.enable {
    nixpkgs.overlays = [
      inputs.chaotic.overlays.default

      (final: prev: {
        epic-games-launcher =
          final.callPackage ../packages/epic-games-launcher.nix {};
      })
    ];

    environment.systemPackages = with pkgs; [
      inputs.oneclient.packages.${pkgs.stdenv.hostPlatform.system}.default
      inputs.bedrock-on-linux.packages.x86_64-linux.default
    ];

    chaotic.cachyos-eac.enable = true;
    services.vice.enable=true;

    specialisation.eac.configuration = {
      boot.kernelPackages = lib.mkForce pkgs.linuxPackages_cachyos-eac-bin;
      boot.loader.systemd-boot.sortKey = "aaa-eac";

      nixpkgs.config.allowUnfreePackages = [
        "epic-games-launcher"
      ];

      environment.systemPackages = with pkgs; [
        epic-games-launcher
      ];
    };




  };
}
