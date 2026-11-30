{ config, inputs, ... }:
let
  system = "aarch64-darwin";
  user = "ianluo";
  darwinModules = import ./_darwin-modules.nix { inherit config; };
in {
  flake.homeConfigurations.ianluo = inputs.home-manager.lib.homeManagerConfiguration {
    pkgs = config.repo.mkPkgs system;
    modules = darwinModules ++ [
      config.flake.modules.homeManager.tailscale
      {
        assertions = [
          {
            assertion = user != "";
            message = "Home Manager user must not be empty.";
          }
          {
            assertion = builtins.match "/Users/.*" "/Users/${user}" != null;
            message = "Darwin home directory must stay under /Users.";
          }
        ];

        xdg.enable = true;

        home.username = user;
        home.homeDirectory = "/Users/${user}";
      }
    ];
  };
}
