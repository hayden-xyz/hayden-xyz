{ config, pkgs, ... }:

{
  programs.git = {
    enable = true;
    package = pkgs.git.override { withLibsecret = true; };
    config.credential = {
      helper = [
        "libsecret"
        "oauth"
      ];
    };
  };
  environment.systemPackages = with pkgs; [
    git-credential-oauth
  ];
}
