# Edit this configuration file to define what should be installed on
# your system.  Help is available in the configuration.nix(5) man page
# and in the NixOS manual (accessible by running ‘nixos-help’).

{ config, pkgs, inputs, username, ... }:

{
	imports = [
		./hardware-configuration.nix
		./modules/locale.nix
		./modules/networking.nix
		./modules/displayManager.nix
		./modules/programs.nix
		./modules/services.nix
		# ./modules/zapret.nix
	];

	nix.settings = {
		auto-optimise-store = true;
		experimental-features = [ "nix-command" "flakes" ];
		substituters = [
			"https://cache.nixos.org"
			"https://nix-community.cachix.org"
			"https://noctalia.cachix.org"
			"https://cache.manic.systems"
		];
		trusted-public-keys = [
			"cache.nixos.org-1:6NCHdD59X431o0gWypbMrAURkbJ16ZPMQFGspcDShjY="
			"nix-community.cachix.org-1:mB9FSh9qf2dCimDSUo8Zy7bkq5CX+/rkCWyvRCYg3Fs="
			"noctalia.cachix.org-1:pCOR47nnMEo5thcxNDtzWpOxNFQsBRglJzxWPp3dkU4="
			"cache.manic.systems-1:s6OZanN8Us8vRi0jVivP3qlMn0cYHBjBALKrNe5nH8s="
		];
	};

	boot.loader.systemd-boot.enable = true;
	boot.loader.efi.canTouchEfiVariables = true;
	boot.kernel.sysctl = {
		"net.ipv4.ip_forward" = 1;
		"net.ipv6.conf.all.forwarding" = 1;
		"vm.swappiness" = 10;
		"vm.vfs_cache_pressure" = 50;
		"vm.dirty_ratio" = 15;
		"vm.dirty_background_ratio" = 5;
  };
	boot.kernelParams = [
		"usbcore.autosuspend=-1"
		"i915.enable_psr=0"
		"i915.enable_dc=0"
		# "i915.enable_fbc=0"
		"i915.enable_guc=0"
		"i915.enable_ips=0"
		"i915.disable_power_well=1"
		"drm_kms_helper.poll=0"
		"intel_idle.max_cstate=4"
	];

	# Аппаратный watchdog: при зависании система сама перезагрузится (вместо ручного power-off)
	systemd.settings.Manager = {
		RuntimeWatchdogSec = "30s";
		RebootWatchdogSec = "10min";
	};

	fileSystems."/mnt/data" = {
		device = "/dev/disk/by-uuid/35fc781b-8e0d-4164-97cf-e94a17439ef2";
		fsType = "ext4";
		options = [ "nofail" "x-systemd.device-timeout=5" ];
	};
	systemd.tmpfiles.rules = [
		"d /mnt/data 0755 ${username} users - -"
	];
	fileSystems."/home/${username}/.local/share/flatpak" = {
		device = "/mnt/data/flatpak/.local/share/flatpak";
		fsType = "none";
		options = [ "bind" "nofail" ];
	};

	fileSystems."/home/${username}/.var/app" = {
		device = "/mnt/data/flatpak/.var/app";
		fsType = "none";
		options = [ "bind" "nofail" ];
	};

	zramSwap = {
		enable = true;
		memoryPercent = 25;
		algorithm = "zstd";
	};

	nix.gc = {
		automatic = true;
		dates = "weekly";
		options = "--delete-older-than 7d"; # Удаляет сборки старше 7 дней
	};

	# Define a user account. Don't forget to set a password with ‘passwd’.
	users.users.${username} = {
		isNormalUser = true;
		description = username;
		home = "/home/${username}";
		extraGroups = [
			"audio"
			"docker"
			"games"
			"input"
			"kvm"
			"networkmanager"
			"render"
			"systemd-journal"
			"uinput"
			"video"
			"wheel"
			"ydotool"
			"lenovoctl"
			"i2c"
		];
		shell = pkgs.fish;
	};

	nixpkgs.config.allowUnfree = true;
	nixpkgs.config.allowDeprecatedx86_64Darwin = true;

	fonts.packages = with pkgs; [
		nerd-fonts.jetbrains-mono
	];

	# This value determines the NixOS release from which the default
	# settings for stateful data, like file locations and database versions
	# on your system were taken. It‘s perfectly fine and recommended to leave
	# this value at the release version of the first install of this system.
	# Before changing this value read the documentation for this option
	# (e.g. man configuration.nix or on https://nixos.org/nixos/options.html).
	system.stateVersion = "25.11"; # Did you read the comment?
}
