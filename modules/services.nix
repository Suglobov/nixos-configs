{ pkgs, username, lib, inputs, ... }:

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
	hardware.i2c.enable = true;
	hardware.keyboard.qmk.enable = true;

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
	services.dbus.enable = true;
	services.udisks2.enable = true;
	services.throttled.enable = true;

	services.tlp = {	#	управления питанием
		enable = true;
		settings = {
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

	# Прошивка (EC/BIOS) на этом IdeaPad ставит бит 38 "Turbo Disable" в
	# MSR_IA32_MISC_ENABLE (0x1a0). Ядро (intel_pstate.store_no_turbo) при этом
	# отвергает запись no_turbo=0 (-EPERM, "Turbo disabled by BIOS..."), поэтому
	# TLP на загрузке не может включить турбо. Сбрасываем бит и переприменяем
	# профиль TLP при загрузке и после выхода из сна.
	systemd.services.tlp-turbo-unlock = {
		description = "Сброс бита Turbo Disable (MSR 0x1a0) и применение профиля TLP";
		wantedBy = [ "multi-user.target" ];
		after = [ "tlp.service" "multi-user.target" ];
		wants = [ "tlp.service" ];
		path = [ pkgs.msr-tools pkgs.coreutils ];
		serviceConfig = {
			Type = "oneshot";
			RemainAfterExit = true;
		};
		script = ''
			# Даём TLP и EC завершить инициализацию
			sleep 5

			# Снимаем бит 38 (Turbo Disable) на всех ядрах, если он установлен
			cur=$(rdmsr 0x1a0 2>/dev/null) || true
			if [ -n "$cur" ]; then
				new=$(printf '%x' $(( 0x$cur & ~(1 << 38) )))
				if [ "$new" != "$cur" ]; then
					wrmsr -a 0x1a0 "0x$new" || true
				fi
			fi

			# Применяем профиль TLP заново (на AC включит турбо)
			${pkgs.tlp}/bin/tlp start || true
		'';
	};
	powerManagement.resumeCommands = ''
		${pkgs.systemd}/bin/systemctl restart tlp-turbo-unlock.service || true
	'';

	services.udev.packages = with pkgs; [
		game-devices-udev-rules # Огромная база правил для DualShock, Xbox, Nintendo и китайских реплик
		vial
	];
	services.udev.extraRules = ''
		# При переподключении BT-клавиатура создаёт новый uhid-узел (event*).
		# У kanata hotplug-наблюдатель умирает после первого отключения устройства,
		# поэтому перезапускаем сервис, чтобы он заново перехватил клавиатуру.
		ACTION=="add", SUBSYSTEM=="input", KERNEL=="event*", ATTRS{name}=="Bluetooth Keyboard", ENV{ID_INPUT_KEYBOARD}=="1", TAG+="systemd", ENV{SYSTEMD_WANTS}+="kanata-replug.service"

		# Доступ для веб-драйвера Machenike / sharkfin
		# SUBSYSTEM=="hidraw", ATTRS{idVendor}=="258a", MODE="0666"
		# Разрешаем доступ к HID-устройству Machenike K500 для WebHID (не поддерживается для этой клавы ПО)
		# KERNEL=="hidraw*", SUBSYSTEM=="hidraw", ATTRS{idVendor}=="258a", ATTRS{idProduct}=="0049", MODE="0666"
		# Если первое правило не сработает, можно временно использовать более широкое:
		# KERNEL=="hidraw*", MODE="0666"

		KERNEL=="uinput", MODE="0660", GROUP="input", OPTIONS+="static_node=uinput"
	'';

	services.kanata = {
		enable = true;
		package = pkgs.kanata-with-cmd;
		keyboards.default = {
			configFile = "/home/${username}/.config/kanata/kanata.kbd";
			# Ждём, пока BT-устройство станет готовым (иначе не успевает зарегистрироваться)
			extraArgs = [ "--wait-device-ms" "1000" ];
		};
	};
	systemd.services.kanata-default = {
		after = [ "mnt-data.mount" "bluetooth.target" ];
		wants = [ "mnt-data.mount" "bluetooth.target" ];
		# path должен быть на верхнем уровне сервиса: внутри serviceConfig
		# это невалидная директива [Service] и systemd её игнорирует
		path = [ pkgs.wtype ];
		serviceConfig = {
			ProtectHome	= lib.mkForce false;
			DynamicUser	= lib.mkForce false;
			User		= username;
			Restart		= "always";
			RestartSec	= "1s";
			SupplementaryGroups = [ "input" "uinput" ];
			Environment = [
				"WAYLAND_DISPLAY=wayland-1"
				"XDG_RUNTIME_DIR=/run/user/1000"
				"XDG_SESSION_TYPE=wayland"
			];
		};
	};
	systemd.services.kanata-replug = {
		description = "Перезапуск kanata при переподключении Bluetooth-клавиатуры";
		serviceConfig = {
			Type = "oneshot";
			ExecStart = "${pkgs.systemd}/bin/systemctl try-restart kanata-default.service";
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

	services.pipewire = {
		enable = true;
		wireplumber = {
			enable = true;
			extraConfig."51-bluez-config" = {
				"monitor.bluez.properties" = {
					# "bluez5.enable-sbc-xq" = true;
					"bluez5.enable-msbc" = true;

					# Настраиваем максимальный битрейт/качество для топовых кодеков (если попадутся такие наушники)
					"bluez5.a2dp.ldac.quality" = "hq"; # Высшее качество для LDAC (вместо адаптивного)
					"bluez5.a2dp.aac.bitratemode" = 0; # Переменный битрейт (VBR) наивысшего качества для AAC
				};
			};
		};
	};

	xdg.mime.enable = true;
	xdg.portal = {
		enable = true;
		extraPortals = with pkgs; [
			xdg-desktop-portal
			xdg-desktop-portal-gtk
			xdg-desktop-portal-wlr
			xdg-desktop-portal-termfilechooser
			inputs.luciole.packages.${pkgs.stdenv.hostPlatform.system}.default
			# kdePackages.xdg-desktop-portal-kde
			# lxqt.xdg-desktop-portal-lxqt
			# xdg-desktop-portal-gnome
		];
		config.common = {
			default = [ "gtk" ];
			"org.freedesktop.impl.portal.FileChooser" = [ "luciole" "termfilechooser" ];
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
