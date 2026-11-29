{
  description = "Aitbytes NixOS — Dell Inspiron 5491 (KDE Plasma 6) + home-manager";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.05";
    home-manager = {
      url = "github:nix-community/home-manager/release-26.05";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    llm-agents = {
      url = "github:numtide/llm-agents.nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs = { self, nixpkgs, home-manager, llm-agents, ... }@inputs:
    let
      system = "x86_64-linux";
    in {
      nixosConfigurations.inspiron = nixpkgs.lib.nixosSystem {
        inherit system;
        specialArgs = { inherit inputs llm-agents; };
        modules = [
          ./hosts/inspiron
          home-manager.nixosModules.home-manager
          {
            home-manager = {
              useGlobalPkgs = true;
              useUserPackages = true;
              backupFileExtension = "hm-bak";
              extraSpecialArgs = { inherit inputs; };
              users.a8taleb = import ./home;
            };
          }
        ];
      };
    };
}
