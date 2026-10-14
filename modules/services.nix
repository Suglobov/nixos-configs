{ pkgs, username, lib, ... }:

{
	hardware.steam-hardware.enable = true;
	hardware.graphics.enable = true;
	# hardware.graphics.extraPackages = with pkgs; [
	# 	mesa
	# 	intel-media-driver
	# 	libva
	# 	libva-vdpau-driver
	# ];
	hardware.uinput.enable = true;
	# hardware.bluetooth.enable = true;
	# hardware.bluetooth.powerOnBoot = true;
	hardware.bluetooth = {
		enable = true;
		powerOnBoot = true;
		settings = {
			General = {
				Experimental = true;		# Открывает видимость BLE клавиатур
				UserspaceHID = true;		# Стабильное автоподключение устройств ввода
			};
		};
	};
	hardware.enableAllFirmware = true;	# Загружает закрытые драйверы для Bluetooth-чипов

	security.polkit.enable = true;
	security.polkit.enablePkexecWrapper = true;

	virtualisation.docker.enable = true;

	services.flatpak.enable = true;
	services.blueman.enable = true;
	services.gnome.gnome-keyring.enable = true;
	services.gvfs.enable = true;
	services.resolved.enable = true;
	services.upower.enable = true;
	services.power-profiles-daemon.enable = false;	#	управления питанием
	services.tlp = {	#	управления питанием
		enable = true;
		settings = {
			TLP_DEFAULT_MODE = "AC";
			TLP_PERSISTENT_DEFAULT = 1;
			DEVICES_TO_ENABLE_ON_STARTUP = "bluetooth";
			# TLP_PD_ENABLE = true; # Включаем эмуляцию power-profiles-daemon
			# --- НАСТРОЙКИ БАТАРЕИ (IdeaPad: только 0 или 1) ---
			START_CHARGE_THRESH_BAT0 = 0;	# не используется на IdeaPad, но TLP требует
			STOP_CHARGE_THRESH_BAT0 = 1;	# 1 = включить режим сохранения (~60%), 0 = выключить
			# --- НАСТРОЙКИ ПРОЦЕССОРА ---
			# При питании от сети — максимальная производительность
			CPU_SCALING_GOVERNOR_ON_AC = "performance";
			CPU_ENERGY_PERF_POLICY_ON_AC = "performance";
			CPU_BOOST_ON_AC = 1;              # ← включить турбо-буст от сети
			CPU_HWP_DYN_BOOST_ON_AC = 1;      # ← динамический буст HWP
			CPU_MAX_PERF_ON_AC = 100;         # ← разрешить 100% производительности (до 4.6 ГГц)
			# При питании от батареи — энергосбережение (или тоже performance, если хотите)
			CPU_SCALING_GOVERNOR_ON_BAT = "powersave";
			CPU_ENERGY_PERF_POLICY_ON_BAT = "balance_power";
			CPU_BOOST_ON_BAT = 0;
			CPU_MAX_PERF_ON_BAT = 80;         # ← от батареи ограничить до 80%
			# Отключаем агрессивное энергосбережение PCIe и USB (иногда вызывает лаги)
			PCIE_ASPM_ON_AC = "performance";
			PCIE_ASPM_ON_BAT = "powersave";
		};
	};
	services.udev.packages = with pkgs; [
		game-devices-udev-rules # Огромная база правил для DualShock, Xbox, Nintendo и китайских реплик
	];
	services.udev.extraRules = ''
		SUBSYSTEM=="power_supply", ACTION=="change", RUN+="${pkgs.systemd}/bin/systemctl restart tlp.service"
	'';

	services.dbus.enable = true;
	services.udisks2.enable = true;

	services.kanata = {
		enable = true;
		keyboards.default = {
			configFile = "/home/${username}/.config/kanata/kanata.kbd";
			# Ждём, пока BT-устройство станет готовым (иначе не успевает зарегистрироваться)
			extraArgs = [ "--wait-device-ms" "2000" ];
		};
	};
	systemd.services.kanata-default = {
		after = [ "mnt-data.mount" "bluetooth.target" ];
		wants = [ "mnt-data.mount" "bluetooth.target" ];
		serviceConfig = {
			ProtectHome	= lib.mkForce false;
			DynamicUser	= lib.mkForce false;
			User		= username;
			Restart		= "always";
			RestartSec	= "1s";
			SupplementaryGroups = [ "input" "uinput" ];
		};
	};

	# services.input-remapper = {
	#		enable = true;
	#		enableUdevRules = true; # Автоматически дает права на чтение геймпадов
	# };

	# services.netbird.enable = true;	#	создание локальной сети через инернет
	# services.zerotierone = { #	создание локальной сети через инернет
	#		enable = true;
	#		joinNetworks = [ "f3797ba7a8883f76" ]; # ID вашей сети из my.zerotier.com
	# };
	services.tailscale = {
		enable = true;
		# Обязательно для Exit Node / Subnet Router
		useRoutingFeatures = "both";	# или "both", если компьютер сам тоже будет пользоваться exit node
	};
	systemd.services.tailscaled.serviceConfig.Environment = [
		"HTTP_PROXY=http://127.0.0.1:7897"
		"HTTPS_PROXY=http://127.0.0.1:7897"
		# Исключаем локальные сети и сам Tailscale из проксирования
		"NO_PROXY=localhost,127.0.0.1,100.64.0.0/10,192.168.0.0/16"
	];

	xdg.mime.enable = true;
	xdg.portal = {
		enable = true;
		extraPortals = with pkgs; [
			xdg-desktop-portal
			xdg-desktop-portal-gtk
			xdg-desktop-portal-wlr
			xdg-desktop-portal-termfilechooser
			# kdePackages.xdg-desktop-portal-kde
			# lxqt.xdg-desktop-portal-lxqt
			# xdg-desktop-portal-gnome
		];
		config.common = {
			default = [ "gtk" ];
			"org.freedesktop.impl.portal.FileChooser" = [ "termfilechooser" ];
			"org.freedesktop.impl.portal.ScreenCast" = [ "wlr" ];
			"org.freedesktop.impl.portal.Screenshot" = [ "wlr" ];
		};
	};

	# Раскладка клавиатуры
	console.useXkbConfig = true;
	services.xserver.xkb = {
		layout = "us,ru";
		variant = "";
		options = "grp:caps_toggle";
	};

	# Сервис VPN
	# systemd.services.amnezia-vpn = {
	#		description = "Amnezia VPN Backend Service";
	#		after = [ "network.target" ];
	#		wantedBy = [ "multi-user.target" ];
	#		serviceConfig = {
	#			Type = "simple";
	#			ExecStart = "${pkgs.amnezia-vpn}/bin/AmneziaVPN-service";
	#			Restart = "always";
	#		};
	# };

	# Включение NumLock для TTY
	systemd.services.numLockOnTty = {
		wantedBy = [ "multi-user.target" ];
		serviceConfig = { Type = "oneshot"; };
		script = ''
			for tty in /dev/tty{1..6}; do
				${pkgs.kbd}/bin/setleds -D +num < "$tty"
			done
		'';
	};
}
