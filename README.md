# HTTPWall for Nix

A flake with the HTTPWall script (the static release build, x86_64-linux and aarch64-linux) and a NixOS module.

```sh
nix run github:httpwall/nix -- --version
```

NixOS:

```nix
{
  inputs.httpwall.url = "github:httpwall/nix";
  outputs = { nixpkgs, httpwall, ... }: {
    nixosConfigurations.web = nixpkgs.lib.nixosSystem {
      system = "x86_64-linux";
      modules = [
        httpwall.nixosModules.default
        { services.httpwall = { enable = true; configFile = ./httpwall.toml; }; }
      ];
    };
  };
}
```

The package is `unfreeRedistributable`: the script is freeware under its EULA, and its source is closed.
