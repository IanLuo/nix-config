{ inputs, ... }:
# orca — desktop ADE for a fleet of parallel coding agents, from
# numtide/llm-agents.nix. The package (selected in llm-agents-packages.nix)
# bundles Orca.app; link it into /Applications so it launches like a normal
# app. `orca open` works without this, but the CLI can't be used from Finder.
{
  flake.modules.homeManager.orca = { pkgs, lib, ... }:
    let
      system = pkgs.stdenv.hostPlatform.system;
      orca = inputs.llm-agents.packages.${system}.orca;
    in {
      home.activation.linkOrcaApp =
        lib.hm.dag.entryAfter [ "writeBoundary" ] ''
          run ln -sfn "${orca}/Applications/Orca.app" "/Applications/Orca.app"
        '';
    };
}
