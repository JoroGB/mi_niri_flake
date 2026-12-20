{
  config,
  pkgs,
  inputs,
  ...
}:
# ← Agregar inputs aquí
{
  imports = [
    ./hardware-configuration.nix
    ./modules/nvidia-settings.nix
    ./modules/portals-conf.nix
    ./modules/sddm-themes.nix
    ./modules/portals-conf.nix
    ./modules/postgres-conf.nix
    ./modules/mongodb-conf.nix
    ./modules/virt-conf.nix
    ./modules/user_service.nix
    # ./modules/pihole-conf.nix
  ];
  nixpkgs.config.permittedInsecurePackages = [
    "openssl-1.1.1w"
    "pnpm-10.29.2"
  ];
  nix.settings = {
    substituters = ["https://cache.nixos-cuda.org"];
    trusted-public-keys = ["cache.nixos-cuda.org:74DUi4Ye579gUqzH4ziL9IyiJBlDpMRn9MBN8oNan9M="];
  };

  fileSystems."/home/joronix/Files" = {
    device = "/dev/disk/by-uuid/38d7f0b9-4a1b-4ce9-b869-4dd755c830e7";
    fsType = "ext4";
  };

  swapDevices = [
    {
      device = "/dev/disk/by-uuid/00dd8b94-737e-4e4e-ba45-eba827433d27";
    }
  ];

  hardware.opentabletdriver.enable = true;
  hardware.opentabletdriver.daemon.enable = true;
  hardware.uinput.enable = true;
  time.timeZone = "America/Costa_Rica";
  time.hardwareClockInLocalTime = true; # configuration.nix o módulo equivalente
  boot = {
    # Configuración del módulo v4l2loopback
    extraModprobeConfig = ''
      options v4l2loopback devices=1 video_nr=10 card_label="OBS Virtual Camera" exclusive_caps=1 binder_linux devices=binder,hwbinder,vndbinder
    '';
    kernelModules = ["v4l2loopback" "ntsync" "uinput" "binder_linux" "ashmem_linux"];
    extraModulePackages = with config.boot.kernelPackages; [
      (config.boot.kernelPackages.v4l2loopback.overrideAttrs (old: {
        postInstall =
          (old.postInstall or "")
          + ''
            rm -f $out/lib/modules/*/modules.*
          '';
      }))
    ];
    supportedFilesystems = ["ntfs"];
    kernel = {
      sysctl = {
        "vm.swappiness" = 10;
        "net.ipv4.ip_unprivileged_port_start" = 53;
      };
    };
    loader = {
      systemd-boot.enable = true;
      efi.canTouchEfiVariables = true;
      systemd-boot.configurationLimit = 10;
    };
  };

  nix.settings.auto-optimise-store = true;
  nix.gc = {
    automatic = true;
    dates = "weekly";
    options = "--delete-older-than 7d";
  };

  hardware.bluetooth.enable = true;
  networking = {
    nftables.enable = true;
    firewall = rec {
      allowedTCPPorts = [3333 3444 80 433];
      allowedTCPPortRanges = [
        {
          from = 1714;
          to = 1764;
        }
      ];
      allowedUDPPortRanges = allowedTCPPortRanges;
    };
    # networkmanager.enable = true;
    # networkmanager.dns = "none";
    # nameservers = ["127.0.0.1"];
    hostName = "nixos";

    wireless = {
      enable = true;
      networks = {
        DOMA = {
          ssid = "DOMA";
          pskRaw = "8ac2623ddfaabbe16e42dbb624a803fd9fcd36dd510b7dacc126758cf9cc4c92";
        };
      };
    };
  };

  # Habilitar Wayland y sesión de login
  # Si hay problemas con aplicaciones con xserver
  # Revisar si se esta ejecutando alguana instancia si no, es problema de variable de entorno
  # pgrep -a Xwayland // este comando revisa si hay instancias de xwayland

  services = {
    xserver = {
      enable = true;
    };

    ollama = {
      enable = true;
      package = pkgs.ollama-cuda;
      # enable = true;
    };
    udisks2 = {
      enable = true;
    };
    caddy = {
      enable = false;
    };
  };

  # Necesario para display manager  / Screen Lock
  # services.displayManager.sddm = {
  #   enable = true;
  #   package = pkgs.kdePackages.sddm;
  # };
  # environment.etc."sddm.conf.d/theme.conf".text = ''
  #   [Theme]
  #   Current=sugar-dark
  #   CursorTheme=Bibata-Modern-Classic
  #   CursorSize=24
  # '';

  # Servicios necesarios

  environment.sessionVariables = {
    # Wayland general
    NIXOS_OZONE_WL = "1";
    WLR_NO_HARDWARE_CURSORS = "1";

    # Cursores
    XCURSOR_THEME = "Bibata-Modern-Classic";
    XCURSOR_SIZE = "24";
  };

  services.flatpak.enable = true;

  users.users.joronix = {
    hashedPassword = "$6$Bl8XVRoJbWMnNcEo$6P0diisPoz/OkrF3QOBpJ0oFOePhn8zF2qI0Nc/XS/kUKq2wSrEBp1nFDwFoHLolGYWM.COJTTbEfrgrAORT.0";
    isNormalUser = true;
    extraGroups = [
      "wheel"
      "docker"
      "video"
    ];
    shell = pkgs.nushell;

    packages = with pkgs; [
      tree
      nushell
      neovim
      zellij
      yazi
    ];
  };

  # virtualisation.waydroid = {
  #   enable = true;
  #   package = pkgs.waydroid-nftables;
  # };
  virtualisation.docker = {
    enable = true;
    rootless = {
      enable = true;
      setSocketVariable = true;
    };
  };

  services.mysql = {
    enable = false;
    package = pkgs.mysql84;
  };

  age.secrets.anki-password = {
    file = ../secrets/anki-password.age;
    owner = "anki-sync-server";
    mode = "0400";
  };
  services.anki-sync-server = {
    enable = true;
    address = "0.0.0.0";
    openFirewall = true;
    port = 27701;
    users = [
      {
        username = "joro";
        passwordFile = config.age.secrets.anki-password.path;
      }
      {
        username = "irene";
        passwordFile = config.age.secrets.anki-password.path;
      }
    ];
  };

  # services.caddy.virtualHosts."jorodeck.duckdns.org".extraConfig = ''
  #   reverse_proxy ${config.services.anki-sync-server.address}:${builtins.toString config.services.anki-sync-server.port}
  # '';
  #
  programs = {
    niri.enable = true;
    mango.enable = true;
    kdeconnect.enable = true;
    xwayland.enable = true;
    firefox.enable = true;
    steam = {
      enable = true;
      remotePlay.openFirewall = true;
      dedicatedServer.openFirewall = true;
      gamescopeSession.enable = true;
      package = pkgs.steam.override {
        extraPkgs = pkgs: with pkgs; [glibc];
      };
    };
    nix-ld = {
      enable = true;
      libraries = with pkgs; [
        glibc
        stdenv.cc.cc.lib
        libcxx # provee libc++
        zlib
        fontconfig
        freetype
        libpng
        libtiff

        # X11 / gráficos (plugin Qt xcb los exige)
        libX11
        libxcb
        libXcomposite
        libXcursor
        libXdamage
        libXext
        libXfixes
        libXi
        libXrandr
        libXrender
        libXtst
        libSM # libSM.so.6 <- te faltaba, ldd lo pedía
        libICE # libICE.so.6 <- te faltaba, ldd lo pedía
        libxkbfile
        libxshmfence # <- te faltaba (lista oficial emulator.nix)
        libxkbcommon # <- te faltaba, Qt xcb lo exige
        xcb-util-cursor # libxcb-cursor.so.0 <- el error original
        xcbutilimage # libxcb-image.so.0
        xcbutilrenderutil # libxcb-render-util.so.0
        xcbutilkeysyms # libxcb-keysyms.so.1
        xcbutilwm # libxcb-icccm.so.4
        libGL
        libGLU
        libdrm
        libgbm # <- te faltaba
        mesa # <- te faltaba (gfxstream)
        libva # <- te faltaba
        vulkan-loader # <- te faltaba
        wayland

        # Audio (el emulador usa esto para el audio simulado del dispositivo)
        alsa-lib
        libpulseaudio

        # Requeridas por qemu-system-x86_64 (el motor real detrás del AVD)
        libuuid # más directo que util-linux para libuuid
        util-linux
        gperftools # provee libtcmalloc_minimal
        ncurses5 # <- te faltaba (lista oficial emulator.nix)
        libbsd

        # Requeridas por el SDK/toolchain en general
        dbus
        systemd # libudev <- te faltaba
        expat
        nspr
        nss
        pciutils
      ];
    };
  };
  fonts = {
    enableDefaultPackages = true;
    fontconfig = {
      enable = true;
    };
    packages = with pkgs; [
      nerd-fonts.jetbrains-mono
      corefonts
    ];
  };
  i18n = {
    supportedLocales = [
      "en_US.UTF-8/UTF-8"
    ];
    inputMethod = {
      enable = true;
      type = "fcitx5";
      fcitx5 = {
        waylandFrontend = true;
        addons = with pkgs; [
          qt6Packages.fcitx5-chinese-addons
          fcitx5-gtk
        ];
      };
    };
  };
  environment.sessionVariables = {
    GTK_IM_MODULE = "fcitx";
    QT_IM_MODULE = "fcitx";
    XMODIFIERS = "@im=fcitx";
    SDL_IM_MODULE = "fcitx";
  };

  nix.settings.experimental-features = [
    "nix-command"
    "flakes"
  ];

  # nixpkgs.config.allowUnfree = true;

  environment.systemPackages = with pkgs; [
    # (callPackage ./pear_desktop.nix {})
    wtype
    pear-desktop
    gcc
    vim
    wget
    git
    curl
    nodejs
    unzip
    lldb
    vscode-extensions.vadimcn.vscode-lldb
    nixos-shell
    direnv
    cron
    python3
    pkg-config
    fastfetch
    vlc
    mpv
    qt6.qtdeclarative
    rnote
    bottom
    guvcview
    #TODO: Esperar a que actualizen anki o cambiarse a la version anterior intalada de nixpkgs
    anki
    # zennotes-desktop
    posting
    # Terminal
    kitty
    alacritty

    # Wayland utils
    wayland-utils
    xwayland-satellite
    xkeyboard_config
    xkbcomp

    # Clipboard
    xclip
    wl-clipboard
    wl-clip-persist
    cliphist

    # Cursores
    bibata-cursors

    # tool niri
    fuzzel # Launcher para Niri
    rofi # Launcher con más features

    # apps
    vesktop
    warp-terminal
    pomodoro
    scrcpy
    android-tools
    android-studio
    # brave
    google-chrome
    vivaldi
    vscode
    postgresql_17_jit
    jetbrains-toolbox
    # zed-editor
    playerctl

    #cam
    ffmpeg
  ];

  services.openssh.enable = true;

  system.stateVersion = "25.05"; # pkgs version
}
