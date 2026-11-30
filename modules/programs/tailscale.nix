{ ... }:
# tailscale — WireGuard mesh VPN, so the owner can reach this Mac's Orca
# remotely. The official macOS app from nixpkgs (`tailscale-gui`, unpacked
# from Tailscale's signed .pkg). The bundle carries the network system
# extension and its helper daemon, so no nix-darwin service is needed.
# Copy it into /Applications so macOS registers the extension on first launch.
#
# Not in home.packages: `tailscale-gui` ships a `bin/tailscale`, and
# unstable-packages already installs the `tailscale` CLI; both would collide
# in the home-manager profile. That CLI talks to this app's local API.
{
  flake.modules.homeManager.tailscale = { pkgs, lib, ... }: {
    home.activation.linkTailscaleApp =
      lib.hm.dag.entryAfter [ "writeBoundary" ] ''
        app="/Applications/Tailscale.app"
        src="${pkgs.tailscale-gui}/Applications/Tailscale.app"
        marker="/Applications/.tailscale-app-from-nix"
        # macOS activates a system extension only from a real bundle inside
        # /Applications — a symlink into the nix store is refused with
        # "App containing System Extension ... must be in /Applications folder".
        # So copy the signed bundle there, and re-copy it on each switch.
        if [ -L "$app" ]; then
          run rm -f "$app"
        fi
        if [ -e "$app" ] && [ ! -w "$app" ]; then
          echo "tailscale: leaving /Applications/Tailscale.app alone (not writable by $USER)"
        elif [ ! -e "$app" ] || [ -f "$marker" ]; then
          run rm -rf "$app"
          run /usr/bin/ditto "$src" "$app"
          run touch "$marker"
        else
          echo "tailscale: leaving /Applications/Tailscale.app alone (not placed by home-manager)"
        fi
      '';
  };
}
