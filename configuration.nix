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

	nix.settings.experimental-features = [ "nix-command" "flakes" ];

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
		"i915.enable_dc=0"	#	ОТКЛЮЧАЕМ DISPLAY C-STATES
		"i915.enable_fbc=0"	#	ОТКЛЮЧАЕМ FRAME BUFFER COMPRESSIONa
		"i915.enable_rc6=0"	#	ОТКЛЮЧАЕМ RC6 (фикс зависаний Intel при выключенных экранах)
		"intel_idle.max_cstate=1"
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
	nix.settings.auto-optimise-store = true;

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
		];
		packages = with pkgs; [ msr-tools ];
		shell = pkgs.fish;
	};

	nixpkgs.config.allowUnfree = true;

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
