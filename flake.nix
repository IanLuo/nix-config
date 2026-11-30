{
  description = "My computer setup";

  inputs = {
    # ─── Infrastructure ─────────────────────────────────────────────────────────
    nixpkgs.url = "github:nixos/nixpkgs/nixos-25.05"; # stable
    nixpkgs-unstable.url = "github:nixos/nixpkgs/nixpkgs-unstable";
    flake-parts.url = "github:hercules-ci/flake-parts";
    import-tree.url = "github:vic/import-tree";

    home-manager.url = "github:nix-community/home-manager";
    home-manager.inputs.nixpkgs.follows = "nixpkgs-unstable";

    # LLM agent CLIs (daily-updated packages + prebuilt binaries).
    # No follows: llm-agents pins its own nixpkgs-unstable (CI-tested combo +
    # Numtide binary cache). See modules/llm-agents-packages.nix.
    llm-agents.url = "github:numtide/llm-agents.nix";

    # cap — the fs board watcher, from GitHub. flake.lock pins the commit.
    cap.url = "github:IanLuo/cap";
    cap.inputs.nixpkgs.follows = "nixpkgs-unstable";

    # In-house tools, from GitHub. No follows: each pins the nixpkgs its build
    # was tested against (fs and memstore need go_1_27 from that pin).
    observe.url = "github:IanLuo/observe";
    # Local git while HTTPS is broken and SSH fetch is slow. The lock pins the
    # same commit pushed to GitHub; move this back to the remote when it is fast.
    fs.url = "git+file:///Users/ianluo/Documents/apps/fs?ref=master";
    memstore.url = "github:IanLuo/memstore";
  };

  outputs = inputs:
    inputs.flake-parts.lib.mkFlake { inherit inputs; } {
      imports = [
        inputs.flake-parts.flakeModules.modules
        (inputs.import-tree ./modules)
      ];

      systems = [
        "aarch64-darwin"
        "aarch64-linux"
      ];
    };
}
