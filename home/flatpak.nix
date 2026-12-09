{ config, ... }:

{
	services.flatpak = {
		enable = true;
		uninstallUnmanaged = false;
		remotes = [{
			name = "flathub";
			location = "https://flathub.org/repo/flathub.flatpakrepo";
		}];
		packages = [
			"com.github.tchx84.Flatseal"	#	настройки flatpack
			"com.valvesoftware.Steam"	#	игры
			"im.fluffychat.Fluffychat"	# matrix чат
			"io.github.flattool.Warehouse"	#	управление пакетами flatpack
			"io.github.plrigaux.sysd-manager"	#	systemd manager
			"io.github.Qalculate.qalculate-qt"	#	калькулятор
			"org.gnome.Logs"	#	journal gui
			"rs.ruffle.Ruffle"	#	открывать swf файлы
			"ru.linux_gaming.PortProton"	#	запуск игра в linux
			# "app.zen_browser.zen"	#	браузер
			# "com.adobe.Flash-Player-Projector"	#	открывать swf файлы
			# "com.dec05eba.gpu_screen_recorder"	#	запись видео с экрана
			# "com.github.dail8859.NotepadNext"	#	текстовый редактор
			# "com.github.marhkb.Pods"	#	для docker
			# "com.github.sdv43.whaler"	#	для docker
			# "com.github.taiko2k.tauonmb"	#	аудио плеер
			# "com.ktechpit.typingmaster"	#	клавиатурный тренажер
			# "com.obsproject.Studio"	#	запись видео с экрана
			# "com.rcloneui.RcloneUI"	#	для rclone
			# "com.sublimehq.SublimeText"	#	редактор кода
			# "io.frama.editide.editide"	#	текстовый редактор
			# "io.github.alamahant.Jasmine"	# запускатель сайтов и сессий
			# "io.github.cmus.cmus"	#	аудио плеер
			# "io.github.quotient_im.Quaternion"	# matrix чат
			# "io.github.seadve.Kooha"	#	запись видео с экрана
			# "net.codelogistics.clicker"	#	кликер
			# "net.imaginaryinfinity.Squiid"	#	калькулятор
			# "no.bragefuglseth.Keypunch"	#	клавиатурный тренажер
			# "no.mifi.losslesscut"	#	обрезать видео
			# "org.clementine_player.Clementine"	#	аудио плеер
			# "org.gnome.design.IconLibrary"	#	иконки
			# "org.gnome.gitlab.wwarner.Solitaire"	#	игры
			# "org.gnome.Lollypop"	#	аудио плеер
			# "org.kde.dolphin"	#	файловый менеджер (xdg-open не открывает)
			# "org.kde.kate"	#	текстовый редактор
			# "org.kde.kruler"	#	экранная линейка
			# "org.kde.ktouch"	#	клавиатурный тренажер
			# "org.kde.kwrite"	#	текстовый редактор
			# "org.mozilla.thunderbird_esr"	# matrix чат
			# "org.notepadng.Notepadng"	#	текстовый редактор
			# "org.pipewire.Helvum"	#	для PipeWire
			# "org.rncbc.qpwgraph"	#	для PipeWire
			# "org.telegram.desktop"	#	мессенджер
			# "org.vinegarhq.Sober"	#	roblax
			# "org.xfce.mousepad"	#	текстовый редактор
			# "page.codeberg.JakobDev.jdSystemMonitor"	#	системный монитор
			# "space.bigrat.mocktail"	#	roblax
		];
		overrides.settings = {
			global = {
				Environment = {
					XCURSOR_THEME = "Banana";
					XCURSOR_SIZE = "60";
					#	XCURSOR_PATH = "/run/host/user-share/icons:/run/host/share/icons:~/.icons";
					TZ = "Europe/Moscow";
				};
				Context.filesystems = [
					"~/.icons:ro"
					#	"/run/current-system/sw/share/icons:ro"
					#	"xdg-config/gtk-3.0:ro"
					#	"xdg-config/gtk-4.0:ro"
				];
			};
		};
	};
}
