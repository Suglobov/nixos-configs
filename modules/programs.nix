{ pkgs, inputs, ... }:

{
	environment.systemPackages = with pkgs; [
		vim
		neovim
		wget
		git
		curl
		fish
		yazi
		home-manager
		ripgrep
		# amneziawg-tools
		# amnezia-vpn
		fuse
		fuse3
		at-spi2-core
		wtype	#	эмулятор нажатия клавиш
		xwayland-satellite	# rootless XWayland из nixpkgs (0.8.3), нужен niri для запуска X11-приложений (Steam и т.п.)
		msr-tools	# чтение/запись MSR (rdmsr/wrmsr), системная утилита для root (сброс бита турбо)
		qmk	#	для настройки кастомной клавиатуры
    vial	#	для настройки кастомной клавиатуры
	];
	environment.sessionVariables = {
		# QS_ICON_THEME = "Tela";
	};

	imports = [
		inputs.luciole.nixosModules.default
		inputs.umbriel.nixosModules.default
	];

	programs.luciole.enable = true;
	programs.umbriel.enable = true;
	programs.niri.enable = true;
	programs.fish.enable = true;
	programs.hyprlock.enable = true;
	programs.nix-ld.enable = true;
	programs.fuse.userAllowOther = true;
	programs.tack.enable = true;
	programs.ydotool.enable = true;

	programs.clash-verge = {
		enable = true;
		serviceMode = true; # Настраивает системную службу
		tunMode = true; # Выдает setcap-права для создания TUN-интерфейса
	};
}
