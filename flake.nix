{
  description = "NixOS system for this machine";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    tanjun-desktop = {
      url = "github:abeb021/tanjun-desktop";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    blood-mp = {
      url = "github:abeb021/blood-mp";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    fetch = {
      url = "github:areofyl/fetch";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    dsh-nix = {
      url = "github:Samuka007/dsh-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs =
    { self, nixpkgs, ... }@inputs:
    let
      username = "abeb-nix";
      agentUsername = "agent-nix";
      system = "x86_64-linux";
    in
    {
      nixosConfigurations = {
        nixos = nixpkgs.lib.nixosSystem {
          inherit system;
          modules = [ ./hosts/nixos ];
          specialArgs = {
            host = "nixos";
            inherit self inputs username;
          };
        };

        # 4 GiB disposable box for coding agents.
        agent = nixpkgs.lib.nixosSystem {
          inherit system;
          modules = [ ./hosts/agent ];
          specialArgs = {
            host = "agent";
            inherit self inputs;
            username = agentUsername;
          };
        };
      };
    };
}
