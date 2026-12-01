{
  # HTTPWall for Nix: the static release build as a package, and a NixOS module (services.httpwall).
  description = "HTTPWall L7 protection script";
  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixos-25.11";
  outputs =
    { self, nixpkgs }:
    let
      systems = [
        "x86_64-linux"
        "aarch64-linux"
      ];
      # The package is unfree (the EULA): allowed here for this one package only.
      forAll =
        f:
        nixpkgs.lib.genAttrs systems (
          system:
          f (
            import nixpkgs {
              inherit system;
              config.allowUnfreePredicate = p: nixpkgs.lib.getName p == "httpwall";
            }
          )
        );
    in
    {
      packages = forAll (pkgs: rec {
        httpwall = pkgs.callPackage ./package.nix { };
        default = httpwall;
      });
      nixosModules.default =
        {
          config,
          lib,
          pkgs,
          ...
        }:
        let
          cfg = config.services.httpwall;
        in
        {
          options.services.httpwall = {
            enable = lib.mkEnableOption "HTTPWall";
            package = lib.mkOption {
              type = lib.types.package;
              default = self.packages.${pkgs.system}.httpwall;
            };
            configFile = lib.mkOption {
              type = lib.types.path;
              description = "The httpwall.toml to run with.";
            };
          };
          config = lib.mkIf cfg.enable {
            users.users.httpwall = {
              isSystemUser = true;
              group = "httpwall";
              extraGroups = [ "httpwall-admin" ];
              home = "/var/lib/httpwall";
            };
            users.groups.httpwall = { };
            users.groups.httpwall-admin = { };
            # The UDP buffer caps an HTTP/3 listener asks for; any value set elsewhere wins.
            boot.kernel.sysctl."net.core.rmem_max" = lib.mkDefault 4194304;
            boot.kernel.sysctl."net.core.wmem_max" = lib.mkDefault 4194304;
            systemd.services.httpwall = {
              description = "HTTPWall L7 protection";
              wantedBy = [ "multi-user.target" ];
              after = [ "network-online.target" ];
              wants = [ "network-online.target" ];
              serviceConfig = {
                Type = "notify";
                User = "httpwall";
                Group = "httpwall";
                ExecStart = "${cfg.package}/bin/httpwall run --file ${cfg.configFile}";
                Restart = "on-failure";
                RestartPreventExitStatus = 1;
                AmbientCapabilities = [ "CAP_NET_BIND_SERVICE" ];
                CapabilityBoundingSet = [ "CAP_NET_BIND_SERVICE" ];
                NoNewPrivileges = true;
                ProtectSystem = "strict";
                ProtectHome = true;
                PrivateTmp = true;
                StateDirectory = "httpwall";
                LogsDirectory = "httpwall";
                RuntimeDirectory = "httpwall";
                RuntimeDirectoryMode = "0771";
                RuntimeDirectoryPreserve = true;
              };
            };
          };
        };
    };
}
