{
	description = "Test flake for memory profiling nix flake check";

	inputs = {
		nixpkgs.url = "github:nixos/nixpkgs?ref=nixos-unstable";
	};

	outputs = { self, nixpkgs }: with nixpkgs.lib;
	let
		configCount = 20;
	in {
		nixosConfigurations = genAttrs (map toString (range 1 configCount)) (n:
			nixosSystem {
				system = "x86_64-linux";
				modules = [({ modulesPath, ... }: {
					imports = [
						"${modulesPath}/virtualisation/proxmox-image.nix"
					];
					networking = {
						hostId = substring 0 8 (concatStrings [ n n n n n n n n ]);
						extraHosts = pipe self.nixosConfigurations [
							(mapAttrsToList (n: v: "192.168.1.${n} ${v.config.networking.hostId}"))
							concatLines
						];
					};
				})];
			}
		);
	};
}
