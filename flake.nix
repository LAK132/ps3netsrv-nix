{
	inputs = {
		nixpkgs.url = "github:nixos/nixpkgs?ref=nixos-unstable";
		ps3netsrv-src = {
			url = "github:aldostools/ps3netsrv/20261110";
			flake = false;
		};
	};

	outputs = { self, nixpkgs, ps3netsrv-src }:
	let
		ps3netsrv-ver = "20261110";

		lib = nixpkgs.lib;

		platforms =
			lib.platforms.linux ++
			lib.platforms.darwin ++
			lib.platforms.windows;
		forAllSystems = lib.genAttrs platforms;
		forAllNixos = lib.getAttrs lib.platforms.linux;

		ps3netsrv-pkg = pkgs: pkgs.callPackage ./package.nix {
			inherit ps3netsrv-src ps3netsrv-ver;
		};
		ps3mkiso-pkg = pkgs: (ps3netsrv-pkg pkgs).overrideAttrs (old:
		let
			exe = pkgs.stdenv.hostPlatform.extensions.executable;
		in
		{
			meta.mainProgram = "ps3mkiso";
			NIX_CFLAGS_COMPILE = (old.NIX_CFLAGS_COMPILE or []) ++ [
				"-DMAKEISO=1"
			];
			postInstall = (old.postInstall or "") + ''
				mv $out/bin/ps3netsrv${exe} $out/bin/ps3mkiso${exe}
			'';
		});

		packages = forAllSystems (system:
			let
				pkgs = nixpkgs.legacyPackages.${system};
				ps3netsrv = ps3netsrv-pkg pkgs;
				ps3mkiso = ps3mkiso-pkg pkgs;
			in
			{
				inherit ps3netsrv ps3mkiso;
				default = ps3netsrv;
			});

		apps = forAllSystems (system:
			let
				ps3netsrv = packages.${system}.ps3netsrv;
				ps3mkiso = packages.${system}.ps3mkiso;
				pkgs = nixpkgs.legacyPackages.${system};
				exe = pkgs.stdenv.hostPlatform.extensions.executable;
			in
			{
				ps3netsrv = {
					type = "app";
					program = "${ps3netsrv}/bin/ps3netsrv${exe}";
					meta.description = "ps3netsrv";
				};
				ps3mkiso = {
					type = "app";
					program = "${ps3mkiso}/bin/ps3mkiso${exe}";
					meta.description = "ps3mkiso";
				};
			});

		overlays.default = final: prev: {
			ps3netsrv = ps3netsrv-pkg final;
			ps3mkiso = ps3mkiso-pkg final;
		};

		nixosModules.default = { config, lib, pkgs, ... }:
			let
				cfg = config.services.ps3netsrv;
				pkg = packages.${pkgs.stdenv.hostPlatform.system}.ps3netsrv;
			in
			{
				options.services.ps3netsrv = {
					enable = lib.mkEnableOption "ps3netsrv";
					package = lib.mkOption {
						type = lib.types.package;
						default = pkg;
						description = "The ps3netsrv package to use";
					};
					rootdirectory = lib.mkOption {
						type = lib.types.path;
						example = "/mnt/media/ps3";
						description = "Games directory";
					};
					port = lib.mkOption {
						type = lib.types.port;
						default = 38008;
						description = "Port to bind to";
					};
					whitelist = lib.mkOption {
						type = lib.types.str;
						example = "192.168.1.*";
						description = "IP address whitelist";
					};
					openFirewall = lib.mkOption {
						type = lib.types.bool;
						default = false;
						description = "Open the firewall for the chosen port";
					};
					user = lib.mkOption {
						type = lib.types.str;
						default = "ps3netsrv";
						description = "User account to run ps3netsrv under";
					};
					group = lib.mkOption {
						type = lib.types.str;
						default = "ps3netsrv";
						description = "Group to run ps3netsrv under";
					};
				};

				config = {
					nixpkgs.overlays = [ overlays.default ];

					users.users.${cfg.user} = lib.mkIf (cfg.enable && cfg.user == "ps3netsrv") {
						isSystemUser = true;
						group = cfg.group;
					};

					users.groups.${cfg.group} = lib.mkIf (cfg.enable && cfg.group == "ps3netsrv") {};

					networking.firewall.allowedTCPPorts =
						lib.mkIf (cfg.enable && cfg.openFirewall) [ cfg.port ];

					systemd.services.ps3netsrv = lib.mkIf cfg.enable {
						description = "ps3netsrv";
						wantedBy = [ "multi-user.target" ];
						after = [ "network.target" ];
						serviceConfig = {
							User = cfg.user;
							Group = cfg.group;
							ExecStart = ''
								${lib.getExe cfg.package} \
									${lib.escapeShellArg cfg.rootdirectory} \
									${toString cfg.port} \
									${lib.escapeShellArg cfg.whitelist}
							'';
							Restart = "on-failure";
							ProtectSystem = "strict";
							ProtectHome = true;
							ReadOnlyPaths = [ cfg.rootdirectory ];
						};
					};
				};
			};
	in
	{
		inherit packages apps overlays nixosModules;
	};
}
