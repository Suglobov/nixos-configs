{ config, pkgs, inputs, username, ... }:
let
  # Сохраняем архитектуру в короткую переменную
  system = pkgs.stdenv.hostPlatform.system;
	# nixpkgs-fresh = inputs.nixpkgs-fresh.legacyPackages.${pkgs.stdenv.hostPlatform.system};
	nixpkgs-fresh = import inputs.nixpkgs-fresh {
    inherit system;
    config.allowUnfree = true;
  };
in
{
	imports = [ inputs.nixdatifier.homeManagerModules.default ];

  programs.nixdatifier = {
    enable = true;
    # autostart = true; # default: true, starts in tray at login
    # ui = false; # command line only
  };

	programs.chromium = {
		enable = true;
		package = (config.lib.nixGL.wrap nixpkgs-fresh.google-chrome);
		commandLineArgs = [
			"--ozone-platform-hint=wayland"
			"--enable-features=WaylandWindowDecorations"
		];
	};

	programs.vscode.enable = true;

	programs.zsh = {
		enable = true;
		enableCompletion = true;
		autosuggestion.enable = true;
		syntaxHighlighting.enable = true;
		dotDir = config.home.homeDirectory;
	};

	programs.yazi = {
		enable = true;
		shellWrapperName = "y";
		package = pkgs.yazi.override {
			_7zz = pkgs._7zz-rar; # Включает поддержку RAR внутри Yazi
		};
		plugins = {
      sys-clipboard = pkgs.yaziPlugins.clipboard;
    };
		# initLua = ''
		# '';
	};

	programs.walker = {	#	запуск программ
		enable = true;
		runAsService = true;
		config = {
			theme = "my-default";
		};
	};

	programs.kakoune.enable = true;	#	редактор кода в терминале
	# programs.vicinae.enable = true;	#	запуск программ и многое другое

	home.packages = with pkgs; [
		_7zz-rar	#	архивато rar
		(appimage-run.override { extraPkgs = pkgs: [ pkgs.libepoxy ]; })
		(libinput.override { eventGUISupport = true; })	#	инструмент для работы с устройствами ввода
		#			hash = "sha256-eFEjCCniMCKeWU0PcZNv+tDYe08SLFPjRplyPY8OFt4=";
		#			owner = "Supreeeme";
		#			repo = "xwayland-satellite";
		#			rev = "v${version}";
		#		};
		#		#		inherit src;
		#		#		name = "${oldAttrs.pname}-${version}-vendor.tar.gz";
		#		#		outputHash = "sha256-BBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBB=";
		#		# });
		#		# Если замена исходников требует обновления зависимостей Cargo (для Rust)
		#		# cargoDeps = oldAttrs.cargoDeps.overrideAttrs (pkgs.lib.const {
		#		src = pkgs.fetchFromGitHub {
		#		version = "0.8.3";
		#	carbonyl	#	браузер в терминале
		#	input-remapper	#	Мощный инструмент для переназначения клавиш джойстика под Wayland/Niri
		#	inputs.noctalia.packages.${system}.default
		#	jstest-gtk	#	Графический интерфейс для калибровки и проверки кнопок геймпада
		#	libinput	#	инструмент для работы с устройствами ввода
		#	nautilus	#	файловый менеджер
		#	nwg-clipman	#	буфер обмена с пред просмотром
		#	telegram-desktop	#	мессенджер
		# (xwayland-satellite.overrideAttrs (oldAttrs: rec {
		# }))
		# alacritty	#	эмулятор терминала
		# anyrun	#	запуск программ
		# candy-icons
		# clash-nyanpasu	#	vpn
		# clashtui	#	vpn
		# clipse	#	история буфера обмена
		# colloid-icon-theme
		# copyq	#	буфер обмена
		# epiphany	# Графический минималистичный браузер
		# flat-remix-icon-theme
		# flclash	#	vpn
		# ghostty	#	эмулятор терминала
		# gpu-screen-recorder	#	запись видео с экрана
		# hyprpicker	#	пикер цвета
		# impala # сетевые подключения
		# input-leap	#	совместное использование компа
		# inputs.hyprkcs.packages.${system}.default	#	визуальная клавиатура
		# inputs.nuhxboard.packages.${system}.default	#	визуальная клавиатура
		# lapce	#	текстовый редактор
		# links2	# Еще один легкий текстовый браузер (с поддержкой графики)
		# mission-center	#
		# mycli	#	командная строка для mysql
		# nchat	#	чат
		# nemo	#	файловый менеджер
		# nushell	#	командная оболочка (аля bash)
		# opensnitch-ui	#
		# papirus-maia-icon-theme
		# qogir-icon-theme
		# qt5.qtgraphicaleffects
		# qt6.qt5compat
		# qt6.qtdeclarative
		# qt6.qtwayland
		# qutebrowser	# Браузер с Vim-управлением
		# tela-icon-theme
		# thunar	#	файловый менеджер
		# tmux	#	консольный мультиплексор терминала
		# translate-shell	#	переводчик консольный
		# w3m	# Консольный текстовый браузер
		# warp	#	передача файлов
		# wayfarer	#	запись видео с экрана
		# weylus	#	для рисования мышкой
		# winboat	#	windows приложения
		# wofi	#	запуск программ
		# xwayland-satellite	#	xwayland для wayland без root
		# ydotool	#	эмуляция мышки и клавы
		# zellij	#	консольный мультиплексор терминала
		#inputs.xwayland-satellite.packages.${system}.default	# xwayland для wayland без root
		adw-gtk3	#
		adwaita-icon-theme
		adwaita-qt	#
		bat	#	вывод в консоль содержимое файла (cat)
		beauty-line-icon-theme
		bemenu	#	запуск программ
		# bottom	#	диспечер процессов (btm)
		bpftrace	#	высокоуровневый язык и инструмент динамической трассировки для ядра Linux, использующий технологию eBPF
		brightnessctl	#	управление яркостью
		broot	#	файловый менеджер в терминале
		# browsh	#	браузер в терминале
		browsr	#	файловый менеджер в терминале
		btop	#	диспечер процессов
		# clash-verge-rev	#	vpn
		cliphist	#	история буфера обмена
		cmus	#	аудио плеер
		ctop	#	для работы с docker
		dbeaver-bin	#	подключаться к базам данных
		ddcutil	#	для изменения настроек монитора
		desktop-file-utils	# помощник для .desktop
		devenv	#	среда разработки в папке
		direnv	#	перменные окружения в директории
		duf	#	свободное место на диске
		dust	#	свободное место на диске
		# dysk	#	свободное место на диске
		easyeffects	#	аудио настройки
		evtest	#	Консольная утилита для проверки системных событий ввода (evdev)
		eza	#	аналог ls
		fastfetch	#	информация о системе в терминале
		fd	#	аналог find (поиск файлов)
		ffmpeg	#
		firefox	#	браузер
		fish	#	командная оболочка (аля bash)
		foot	#	эмулятор терминала
		fuzzel	#	запуск программ
		fzf	#	лейзи поиск
		gamescope	#	мини wayland для запуска игр
		gcc	#	компилятор для c
		gifski	#	конвертор видео и тд
		gimp	#	редактор картинок
		# gost	#
		grim	#
		# helix	#	редактор кода в терминале
		# htop	#	диспечер процессов
		imagemagick	#	редактор картинок
		imv	#	просмотр картинок
		inputs.fresh.packages.${system}.default	#	редактор кода в терминале
		inputs.noctalia-v4.packages.${system}.default	#	панельки
		inputs.noctalia-v5.packages.${system}.default	#	панель
		# nixpkgs-fresh.telegram-desktop	#	мессенджер
		nixpkgs-fresh.clash-verge-rev	#	vpn
		# handy	#	голосовой ввод
		jq	#
		kanagawa-icon-theme
		kdePackages.dolphin	#	файловый менеджер
		kdePackages.kate	#	текстовый редактор
		kdePackages.konsole	#	эмулятор терминала
		# kdePackages.kio-extras
		keyboard-layout-editor	#	просмотр раскладки клавиатуры (все 4 уровня)
		kitty	#	эмулятор терминала
		lazydocker	#	для работы с docker
		lazygit	#	для работы с git
		lazyjournal	#	для работы journalctl
		libgnomekbd	#	клавиатура
		libxkbcommon	#	для раскладок клавиатуры
		linuxConsoleTools	#
		lnav	#
		loupe	#	просмотр картинок
		lxappearance	#	GUI для просмотра тем
		lxqt.lxqt-policykit	#
		# micro	#	текстовый редактор из терминала
		mpv	#	видео проигрыватель
		mpvpaper	#
		navi	#	интеративные подсказки для терминала
		ncdu	#	свободное место на диске
		ncpamixer	#	управление звуком в консоли
		neovim	#	редактор кода в терминале
		networkmanagerapplet	#	сетевые настройки
		nload	#	трафик сети
		nsxiv	#	просмотр картинок
		numix-icon-theme-square
		nwg-look	#	GUI для просмотра тем
		onboard	#	вирутаульная клавиатура
		opencode	#	ии
		p7zip	#	архиватор
		pamixer	#	управление звуком в консоли (выводит информацию)
		pantheon.elementary-files	#	файловый менеджер
		papirus-icon-theme
		pavucontrol	#	управление звуком
		perf	# cli для анализа производительности
		playerctl	#	управление плеерами в консоли
		pulsemixer	#	управление звуком в консоли
		python3
		python3Packages.pygobject3
		qjournalctl	#	journal gui
		quickshell	#	создание панелек
		rclone	#	монтирование удаленных каталогов в системе
		ripdrag	#	перетаскивание файлов в терминале
		ripgrep	#	поиск в файлах
		rofi	#	запуск программ
		rose-pine-icon-theme
		satty	#	screenshot annotation tool
		shared-mime-info	#	для mime типов
		slurp	#	выбор области экрана
		squeekboard	#	клавиатура
		sshfs	#	монтирование удаленных каталогов
		superfile	#	файловый менеджер в терминале
		swayimg #	просмотр картинок
		television	#	для поиска
		termshark	#	анализатор трафика сети
		tesseract	#	распознавание текста на картинках
		tldr	#	вывод в консоль справки по командам (man)
		tree	#	вывод в консоль содержимое папки как дерево
		vlc	#	видео проигрыватель
		wev	# wayland event viewer события wayland
		wf-recorder	#	запись видео с экрана
		wifitui	#	сетевые настройки
		wiremix	#	управление звуком
		wl-clipboard	#	буфер обмена
		wlrctl	#	управление звуком
		wvkbd	#	клавиатура
		xcursor-viewer	#	просмотр курсоров
		xdg-desktop-portal	#	портал для приложений
		xplr	#	файловый менеджер в терминале
		zbar	#	сканирования и расшифровки штрих-кодов и QR-кодов
		zed-editor	#	редактор кода
		zoxide	#	быстрый переход по папкам, в которых был раньше чаще
    kitty.terminfo	#	для kitty
	];
}
