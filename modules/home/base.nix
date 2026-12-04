{config, pkgs, inputs, lib,  ...}:

{
  imports = [
    inputs.zen-browser.homeModules.beta
  ];

  home.sessionPath = [
    "~/.local/bin"
    "~/.cargo/bin"
  ];

  programs.zen-browser = {
    enable = true;
    setAsDefaultBrowser = true;
  };


}
