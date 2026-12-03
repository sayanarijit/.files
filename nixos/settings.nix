{
  config,
  pkgs,
  lib,
  inputs,
  ...
}: let
  # Personal Info
  # Stolen from https://github.com/JonathanReeve/dotfiles
  name = "Arijit Basu";
  email = "sayanarijit@gmail.com";
  username = "sayanarijit";
  homedir = "/home/${username}";

  unstable = import <nixpkgs-unstable> {};

  nnnWithIcons = pkgs.nnn.override {withNerdIcons = true;};

  pythonWithPkgs = pkgs.python3.withPackages (p:
    with p; [
      pip
      pynvim
      isort
      black
      mypy
      flake8
      poetry-core
      weasyprint
    ]);
in {
  imports = [
    inputs.noctalia-greeter.nixosModules.default
    inputs.agenix.nixosModules.default
  ];
  nix = {
    settings = {
      extra-substituters = ["https://noctalia.cachix.org"];
      extra-trusted-public-keys = ["noctalia.cachix.org-1:pCOR47nnMEo5thcxNDtzWpOxNFQsBRglJzxWPp3dkU4="];
      experimental-features = ["nix-command" "flakes"];
      trusted-users = ["root" "sayanarijit"];
      auto-optimise-store = true;
    };

    gc = {
      automatic = true;
      randomizedDelaySec = "14m";
      options = "--delete-older-than 10d";
    };
  };

  boot = {
    # Clean /tmp on reboot
    tmp.cleanOnBoot = true;

    # Bootloader
    loader = {
      timeout = 0; # Faster boot
      systemd-boot = {
        enable = true;
        configurationLimit = 3;
      };
      efi.canTouchEfiVariables = true;
    };

    # NixOS uses NTFS-3G for NTFS support.
    supportedFilesystems = ["ntfs"];

    # # Kernel
    # kernel.sysctl."vm.overcommit_memory" = "1";
    #
    # # For Elasticsearch
    # kernel.sysctl."vm.max_map_count" = "262144";

    # https://discourse.nixos.org/t/realtek-audio-sound-card-not-recognized-by-pipewire/36637/2
    kernelParams = ["snd-intel-dspcfg.dsp_driver=1"];
    extraModprobeConfig = ''
      options snd-hda-intel model=auto
    '';
  };

  networking = rec {
    # networking.wireless.enable = true; # Enables wireless support via wpa_supplicant.

    # Configure network proxy if necessary
    # networking.proxy.default = "http://user:password@proxy:port/";
    # networking.proxy.noProxy = "127.0.0.1,localhost,internal.domain";

    # Manual DNS servers
    nameservers = [
      "1.1.1.1"
      "8.8.4.4"
      "8.8.8.8"
      "9.9.9.9"
    ];

    # Enable networking
    networkmanager = {
      enable = true;
      insertNameservers = nameservers;
    };

    # Disable resolvconf auto update
    resolvconf.enable = false;

    nftables = {
      enable = true;
      flushRuleset = false;
    };

    firewall = {
      trustedInterfaces = ["incusbr0" "p2p-wl+"];
      allowedTCPPorts = [7236 7250];
      allowedUDPPorts = [7236 5353];
    };
  };

  # Set your time zone.
  time.timeZone = "Asia/Kolkata";

  # Select internationalisation properties.
  i18n = {
    defaultLocale = "en_IN";
    extraLocaleSettings = {
      LC_ADDRESS = "en_IN";
      LC_IDENTIFICATION = "en_IN";
      LC_MEASUREMENT = "en_IN";
      LC_MONETARY = "en_IN";
      LC_NAME = "en_IN";
      LC_NUMERIC = "en_IN";
      LC_PAPER = "en_IN";
      LC_TELEPHONE = "en_IN";
      LC_TIME = "en_IN";
    };
  };

  fonts.packages = with pkgs; [
    font-awesome
    material-icons
    powerline-fonts
    powerline-symbols
    nerd-fonts.symbols-only
  ];

  systemd = {
    network.wait-online.enable = false; # Optimize boot time by not waiting for network
    user.services.rclone-gdrive = {
      enable = false;
      description = "Google Drive mount using rclone";
      after = ["network-online.target"];
      wantedBy = ["default.target"];
      serviceConfig = {
        ExecStartPre = "${pkgs.coreutils}/bin/mkdir -p %h/GDrive";
        ExecStart = "${pkgs.rclone}/bin/rclone mount gdrive: %h/GDrive --vfs-cache-mode full";
        ExecStop = "${pkgs.fuse}/bin/fusermount -u %h/GDrive";
        Restart = "on-failure";
        RestartSec = "10s";
        Environment = ["PATH=/run/wrappers/bin:$PATH"];
      };
    };
  };

  services = {
    # Enable CUPS to print documents.
    printing = {
      enable = true;
      drivers = with pkgs; [
        # hplipWithPlugin  # TODO: uncomment
      ];
    };
    avahi.enable = true;
    # Important to resolve .local domains of printers, otherwise you get an error
    # like  "Impossible to connect to XXX.local: Name or service not known"
    avahi.nssmdns4 = true;
    fstrim.enable = true;

    # power management
    tuned.enable = true;
    upower.enable = true;

    # Automount disks
    devmon.enable = true;
    gvfs.enable = true;
    udisks2.enable = true;

    # Thumbnail generation for file managers
    tumbler.enable = true;

    # # Fingerprint reader support
    # fprintd = {
    #   enable = true;
    #   # tod = {
    #   #   enable = true;
    #   #   driver = pkgs.libfprint-2-tod1-goodix;
    #   # };
    # };

    ipp-usb.enable = true; # USB support for scanner

    pcscd.enable = true;

    # ollama = {
    #   enable = true;
    #   package = pkgs.ollama-cuda; # Use the CUDA-built package
    # };

    # Configure keymap in X11
    xserver = {
      enable = true;
      xkb = {
        layout = "us";
        variant = "";
      };

      # Key repeat
      displayManager.sessionCommands = ''
        ${pkgs.xset}/bin/xset r rate 200 50
      '';
    };

    # desktopManager.plasma6.enable = true;  # https://github.com/noctalia-dev/noctalia-shell/issues/1440

    # displayManager.sddm = {
    #   enable = true;
    #   # theme = "sddm-astronaut-theme";
    #   extraPackages = with pkgs; [
    #     kdePackages.qt6ct
    #     kdePackages.qtmultimedia
    #   ];
    #   # settings = {
    #   #   Autologin = {
    #   #     User = "sayanarijit";
    #   #     Session = "niri.desktop";
    #   #   };
    #   # };
    # };
    displayManager.noctalia-greeter = {
      enable = true;
      settings = {
        cursor = {
          theme = "Bibata-Modern-Ice";
          size = 24;
          path = "${pkgs.bibata-cursors}/share/icons";
        };
      };
    };

    pipewire = {
      enable = true;
      alsa.enable = true;
      alsa.support32Bit = true;
      pulse.enable = true;
      jack.enable = true;
      # wireplumber.enable = true;

      # use the example session manager (no others are packaged yet so this is enabled by default,
      # no need to redefine it in your config for now)
      #media-session.enable = true;
    };

    pulseaudio.enable = false;

    # Enable the OpenSSH daemon.
    openssh.enable = false;
  };

  hardware = {
    bluetooth.enable = true;

    # OpenGL
    graphics = {
      enable = true;
      # driSupport = true;
    };

    keyboard.qmk.enable = true;

    # Scanner
    sane = {
      enable = true;
      extraBackends = with pkgs; [
        # hplipWithPlugin  # TODO: uncomment
      ];
    };
  };

  xdg = {
    portal = {
      enable = true;
      # wlr.enable = true;
      # lxqt.enable = true;
      # xdgOpenUsePortal = true;
      extraPortals = with pkgs; [
        pkgs.kdePackages.xdg-desktop-portal-kde
        pkgs.xdg-desktop-portal-gtk
        pkgs.xdg-desktop-portal-wlr
        # pkgs.xdg-desktop-portal-hyprland
      ];
      config = {
        common = {
          default = "gtk";
        };
      };
    };
  };

  users.users.sayanarijit = {
    isNormalUser = true;
    description = "Arijit Basu";
    extraGroups = ["networkmanager" "wheel" "wireshark" "docker" "lxd" "kvm" "incus-admin"];
    shell = pkgs.zsh;
    # packages = with pkgs; [
    #   firefox
    # ];
  };

  # Allow unfree packages
  nixpkgs = {
    config = {
      allowUnfree = true;
      # cudaSupport = true;
      nvidia.acceptLicense = true;
      problems.handlers = {
        asgi-csrf.broken = "warn"; # or "ignore"
      };
      permittedInsecurePackages = [
        "electron-39.8.10"
      ];
    };
  };

  # List packages installed in system profile. To search, run:
  # $ nix search wget
  environment = {
    # https://discourse.nixos.org/t/dolphin-does-not-have-mime-associations/48985
    etc."/xdg/menus/applications.menu".text = builtins.readFile "${pkgs.kdePackages.plasma-workspace}/etc/xdg/menus/plasma-applications.menu";
    systemPackages = with pkgs; [
      vim
      curl
      # sddm-astronaut
      # cudaPackages.cudatoolkit
      # wireshark
    ];

    # etc = {
    #   "wireplumber/bluetooth.lua.d/51-bluez-config.lua".text = ''
    #     bluez_monitor.properties = {
    #       ["bluez5.enable-sbc-xq"] = true,
    #       ["bluez5.enable-msbc"] = true,
    #       ["bluez5.enable-hw-volume"] = true,
    #       ["bluez5.headset-roles"] = "[ hsp_hs hsp_ag hfp_hf hfp_ag ]"
    #     }
    #   '';
    # };
  };

  # Some programs need SUID wrappers, can be configured further or are
  # started in user sessions.
  # programs.mtr.enable = true;
  programs = {
    zsh.enable = true;
    nix-ld.enable = true;

    gnupg.agent = {
      enable = true;
      enableSSHSupport = true;
      pinentryPackage = pkgs.pinentry-curses;
    };

    # wireshark.enable = true;
    # hyprland.enable = true;

    niri.enable = true;
    xwayland.enable = true;

    # steam = {
    #   enable = true;
    #   remotePlay.openFirewall = true; # Open ports in the firewall for Steam Remote Play
    #   dedicatedServer.openFirewall = true; # Open ports in the firewall for Source Dedicated Server
    # };

    thunar = {
      enable = true;
      plugins = with pkgs; [
        thunar-archive-plugin
        thunar-media-tags-plugin
        thunar-volman
      ];
    };
  };

  virtualisation = {
    podman = {
      enable = true;

      # Create a `docker` alias for podman, to use it as a drop-in replacement
      dockerCompat = false;

      # Required for containers under podman-compose to be able to talk to each other.
      defaultNetwork.settings.dns_enabled = true;
    };

    docker.enable = true;
    # lxd.enable = true;
    incus.enable = true;
  };

  # Security
  security = {
    rtkit.enable = true;
    sudo.wheelNeedsPassword = true;
    # pam.services = {
    #   login.fprintAuth = true;
    # };
    pki.caCertificateBlacklist = [
      "Comodo AAA Services root"
    ];
  };

  age = {
    identityPaths = ["${homedir}/.config/cottage/identity/age" "${homedir}/.ssh/id_rsa"];
    secrets = {
      pypirc = {
        file = ./files/.secrets/pypirc.cott.age;
        path = "${homedir}/.pypirc";
        owner = username;
      };
      npmrc = {
        file = ./files/.secrets/npmrc.cott.age;
        path = "${homedir}/.npmrc";
        owner = username;
      };
      ssh_config = {
        file = ./files/.secrets/ssh/config.cott.age;
        path = "${homedir}/.ssh/config";
        owner = username;
      };
      ssh_id_ed25519 = {
        file = ./files/.secrets/ssh/id_ed25519.cott.age;
        path = "${homedir}/.ssh/id_ed25519";
        owner = username;
      };
    };
  };

  # Home Manager needs a bit of information about you and the
  # paths it should manage.
  home-manager.useGlobalPkgs = true;
  home-manager.useUserPackages = true;
  home-manager.sharedModules = [
    inputs.noctalia.homeModules.default
  ];
  home-manager.users."${username}" = {
    home = {
      username = username;
      homeDirectory = homedir;

      file = {
        ".ssh/id_rsa.pub".source = ./files/ssh/id_rsa.pub;
        ".ssh/id_ed25519.pub".source = ./files/ssh/id_ed25519.pub;
        # ".config/i3/config".source = ./files/i3/config;
        # ".config/i3status/config".source = ./files/i3status/config;
        # ".config/alacritty/alacritty.yml".source =
        #   ./files/alacritty/alacritty.yml;
        # ".config/wezterm/wezterm.lua".source = ./files/wezterm/wezterm.lua;
        ".config/ghostty/config".source = ./files/ghostty/config;
        ".config/nvim/lua/options.lua".source = ./files/nvim/lua/options.lua;
        ".config/nvim/lua/plugins.lua".source = ./files/nvim/lua/plugins.lua;
        ".config/nvim/lua/util.lua".source = ./files/nvim/lua/util.lua;
        ".config/nvim/lua/keys.lua".source = ./files/nvim/lua/keys.lua;
        # ".config/xplr/init.lua".source = ./files/xplr/init.lua;
        ".config/xplr/plugins/fennel.lua".source = ./files/xplr/plugins/fennel.lua;
        ".gnupg/gpg.conf".source = ./files/gnupg/gpg.conf;
        ".newsboat/urls".source = ./files/newsboat/urls;
        ".config/niri/config.kdl".source = ./files/niri/config.kdl;
        # ".config/mako/config".source = ./files/mako/config.toml;
        # ".config/waybar/config.jsonc".source = ./files/waybar/config.jsonc;
        # ".config/waybar/style.css".source = ./files/waybar/style.sass;
        # ".config/waybar/power_menu.xml".source = ./files/waybar/power_menu.xml;
        # ".config/waybar/mediaplayer.sh" = {
        #   source = ./files/waybar/mediaplayer.sh;
        #   executable = true;
        # };
        ".local/bin/wallpaper-of-the-day.sh" = {
          source = ./files/bin/wallpaper-of-the-day.sh;
          executable = true;
        };
        # ".local/bin/ftwind" = {
        #   source = ./files/bin/ftwind;
        #   executable = true;
        # };
        # ".local/bin/lipsum" = {
        #   source = ./files/bin/lipsum;
        #   executable = true;
        # };
        # ".local/bin/elmtags.py" = {
        #   source = ./files/bin/elmtags.py;
        #   executable = true;
        # };
      };

      packages = with pkgs; [
        # audio-recorder
        # betterbird
        # blueman
        # datasette
        # diskonaut
        # eza # ls replacement
        # glxinfo
        # grunt
        # http-prompt
        # imgp
        # jitsi-meet
        # kdePackages.dolphin
        # kdePackages.kirigami
        # kdePackages.plasma-workspace # https://discourse.nixos.org/t/dolphin-does-not-have-mime-associations/48985
        # kdePackages.xwaylandvideobridge # Screen sharing
        # libsForQt5.kcalc
        # lmstudio
        # logseq # A privacy-first, open-source platform for knowledge management and collaboration
        # mako # A lightweight Wayland notification daemon
        # mcfly # Fly through your shell history. Great Scott!
        # mpd # Music Player Daemon
        # openshot-qt
        # poetry
        # rnix-lsp # Nix language server
        # sc-im # spreadsheet
        # simplescreenrecorder
        # slack
        # swaybg
        # swaylock
        # swayosd
        # swww
        # terraform
        # terraform-ls
        # transmission
        # unstable.devbox
        # unstable.ollama
        # unstable.qrscan
        # unstable.wrangler
        # unstable.xplr
        # unstable.youtube-dl
        # vls
        # waybar
        # waybar-mpris
        # wezterm
        # wluma
        # zoom-us
        # zoxide
        act # Run GitHUb actions locally
        age
        alacritty
        amfora # A fancy terminal browser for the Gemini protocol.
        android-studio
        aria2
        asciinema # Terminal session recorder
        atac # A simple API client (postman like) in your terminal
        awscli2
        azure-cli
        bandwhich
        bash-completion
        bash-language-server
        bat # cat replacement
        bitwarden-cli
        blender
        bluetui
        bottom
        broot
        btop
        cacert
        cachix
        cava
        circleci-cli # CircleCI CLI
        clang-tools
        clipboard-jh
        cliphist # Wayland clipboard manager with support for multimedia
        codex
        coreutils # GNU coreutils
        cups
        curl
        dbus
        dfu-util
        diagnostic-languageserver
        diffnav # A git diff pager based on delta but with a file tree, à la GitHub.
        discord
        distrobox
        dive # Docker A tool for exploring each layer in a docker image
        dmidecode
        dnsutils
        docker-compose
        dockerfile-language-server
        doggo # 🐶 Command-line DNS Client for Humans. Written in Golang
        dragon-drop
        easyeffects
        elmPackages.elm
        elmPackages.elm-format
        elmPackages.elm-language-server
        elmPackages.elm-live
        elmPackages.elm-test
        eslint
        evolution-data-server
        eww
        exiftool
        fd
        feh
        fend # Arbitrary-precision unit-aware calculator
        ffmpeg
        firefox
        fish
        flyctl
        fontfor # Find fonts which can show a specified character and preview them in terminal or browser.
        frp
        fselect
        fuzzel # App launcher and fuzzy finder for Wayland, inspired by rofi(1) and dmenu(1).
        fzf
        gcc
        gcc-arm-embedded
        geckodriver
        gemini-cli
        gh
        ghostscript
        gimp
        git
        glow
        gnome-keyring
        gnome-network-displays
        gnumake
        gnuplot # benchmark tests
        go # The Go programming language
        google-chrome
        google-cloud-sdk
        gpp
        gpu-screen-recorder
        gradle
        graphql-language-service-cli
        graphviz
        grex # https://github.com/pemistahl/grex
        grim # screenshot
        helix
        helm-ls
        helmfile
        heroku # Heroku CLI
        highlight
        htmldoc
        htmlhint
        httpie # curl replacement
        hugo
        hunspell
        hyperfine # A command-line benchmarking tool
        hyprpicker
        imagemagick
        inetutils
        infracost
        inotify-tools
        irssi
        jf
        jpegoptim
        jrnl
        k9s
        kakoune
        keymapp
        killall
        kitty
        krew
        krita
        kubectl
        kubefwd
        kubernetes-helm
        kubetail
        labwc
        lazygit # Git TUI
        libjpeg
        libnotify
        libreoffice
        libtool
        libusb1
        libva-utils
        lsd # ls replacement
        lshw # ls for hardware
        lsix # ls for images
        luajit
        luajitPackages.luacheck
        luarocks
        lz4 # Extremely Fast Compression algorithm, for compressing frames when animating
        massren
        maven
        mdbook
        mermaid-cli
        mmv-go
        mongodb-compass
        mongodb-tools
        mongosh
        mpv
        navi
        ncdu # Disk utilization viewer
        nemo
        netcat
        netscanner # Terminal Network scanner & diagnostic tool with modern TUI
        networkmanagerapplet
        newsboat
        nil
        niv # Easy dependency management for Nix projects
        nix-direnv
        nix-index
        nixpkgs-fmt
        nmap
        nnnWithIcons
        nodejs
        nushell
        obsidian
        obsidian-export # Rust library and CLI to export an Obsidian vault to regular Markdown
        openapi-generator-cli
        openssl
        ops
        ouch
        overskride # A simple yet powerful bluetooth client.
        p11-kit # Terminal colors
        pandoc # File converter
        pass
        pavucontrol # PulseAudio volume control
        pciutils
        peek
        pgadmin4-desktopmode
        pgcli # postgres cli
        pistol
        playerctl
        pnpm
        podman-compose
        postgresql
        presenterm # A markdown terminal slideshow tool
        prettier
        prettierd
        pstree
        pueue
        pyrefly
        pyright
        pythonWithPkgs
        qemu
        qmk
        qrcp
        qt6Packages.qt6ct
        quickshell
        ranger # A VIM-inspired filemanager for the console
        rclone # Rclone syncs your files to cloud storage: Google Drive, S3, Swift, Dropbox, Google Cloud Storage, Azure, Box and many more.
        rdfind
        redis
        ripgrep
        ronn # convert markdown files to manpages
        ruff
        sass
        sd # sed replacement
        selectdefaultapplication
        shellcheck
        shfmt
        shotcut
        shotcut
        simple-scan
        skim # sk: fzf alternative in rust
        slurp # select utility
        sops
        sql-formatter
        sqlite
        sqlitebrowser
        sqruff
        sshs
        statix
        steampipe # Zero-ETL, infinite possibilities. Live query APIs, code & more with SQL. No DB required.
        stylelint
        stylua
        sunshine
        swagger-codegen
        sxiv
        sysctl
        tabbed
        tabiew # A lightweight TUI application to view and query tabular data files, such as CSV, TSV, and parquet.
        taplo
        tcpdump
        telegram-desktop
        terser
        tflint
        tfsec
        tldr
        tor-browser
        transmission_4-gtk
        trash-cli
        tree
        ttyd
        txt2man
        ty # An extremely fast Python type checker, written in Rust.
        typescript
        typescript-language-server
        udiskie # Automounter for removable media
        universal-ctags # Tags creator for vim
        unrar
        unstable.alejandra
        unstable.cargo
        unstable.cargo-edit
        unstable.clippy
        unstable.cmake
        unstable.devenv
        unstable.f2
        unstable.ghostty
        unstable.jq # JSON viewer
        unstable.jujutsu
        unstable.kustomize
        unstable.llama-cpp
        unstable.lua-language-server
        unstable.mise
        unstable.mprocs
        unstable.numbat
        unstable.progress
        unstable.rust-analyzer
        unstable.rustc
        unstable.rustfmt
        unstable.slides
        unstable.tesseract5
        unstable.tree-sitter
        unstable.vhs
        unstable.yarn
        unstable.zig
        unzip
        upx
        uv
        uxplay
        vale
        velero
        vifm
        vim
        vim-language-server
        viu
        vivid
        vlc
        vscode
        vscode-langservers-extracted
        vulkan-tools
        wasm-pack
        webcamoid
        websocat
        websocketd
        wf-recorder # Wayland screen recorder
        wget
        wl-clipboard # clipboard
        wl-screenrec # Screen recorder
        wlsunset
        wpaperd
        wrk # Modern HTTP benchmarking tool improved
        xclip
        xdotool
        xleak # A fast terminal Excel viewer with an interactive TUI. Features full-text search, formula display, lazy loading for large files, clipboard support, and export to CSV/JSON. Built with Rust and ratatui.
        xsane
        xterm
        xwayland-satellite
        xz
        yaml-language-server
        yamlfix
        yamllint
        yank
        yazi
        yq # YAML viewer
        zathura
        zed-editor
        zenith-nvidia # Zenith - sort of like top or htop but with zoom-able charts, CPU, GPU, network, and disk usage
        zip
        zsa-udev-rules
        zsh-syntax-highlighting
      ];
    };

    programs = {
      noctalia.enable = true;
      direnv = {
        enable = true;
        nix-direnv.enable = true;
      };

      neovim = {
        enable = true;
        defaultEditor = true;

        withRuby = false;
        withPython3 = false;

        package = unstable.neovim-unwrapped;

        extraConfig = ''
          luafile ${./files/nvim/lua/util.lua}
          luafile ${./files/nvim/lua/options.lua}
          luafile ${./files/nvim/lua/plugins.lua}
          luafile ${./files/nvim/lua/keys.lua}
        '';
      };

      tmux = {
        enable = true;
        # tmuxp = { enable = true; };
        tmuxinator = {enable = true;};
        plugins = with pkgs.tmuxPlugins; [
          fzf-tmux-url
          fpp
          gruvbox
          resurrect
          copycat
        ];
        extraConfig = builtins.readFile ./files/tmux.conf;
      };

      git = {
        enable = true;
        settings = {
          user = {
            name = name;
            email = email;
          };
          init.defaultBranch = "main";
          push.autoSetupRemote = true;
        };
        signing = {
          signByDefault = true;
          key = "0F8EF5258DC38077";
        };
        ignores = [".DS_Store" "*~" "*.swp" ".null-ls_*.md"];
        # Extensions
        lfs.enable = true;
      };

      delta = {
        enable = true;
        enableGitIntegration = true;
      };

      fzf = {
        enable = true;
        # enableZshIntegration = true;
      };

      zsh = {
        enable = true;
        enableCompletion = true;
        autosuggestion.enable = true;
        initContent = ''
          ${builtins.readFile ./files/zshrc};
          source ${pkgs.zsh-syntax-highlighting}/share/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh
        '';
        oh-my-zsh = {
          enable = true;
          theme = "robbyrussell";
          plugins = ["git" "python"];
        };
      };

      java = {
        enable = true;
        package = pkgs.jdk11;
      };

      # obs-studio = {
      #   enable = true;
      #   package = (
      #     pkgs.obs-studio.override {
      #       cudaSupport = true;
      #     }
      #   );
      #   plugins = with pkgs.obs-studio-plugins; [
      #     wlrobs
      #     obs-backgroundremoval
      #     obs-pipewire-audio-capture
      #     # obs-vaapi #optional AMD hardware acceleration
      #     obs-gstreamer
      #     obs-vkcapture
      #   ];
      # };
      #
      xplr = {
        enable = true;
        plugins = {
          xpm = pkgs.fetchFromGitHub {
            owner = "dtomvan";
            repo = "xpm.xplr";
            rev = "main";
            sha256 = "sha256-L41RBzOf7YvmYLeeSUQrh6fqMmRxxFR66arLPnty65s=";
          };
        };

        extraConfig = builtins.readFile ./files/xplr/init.lua;
      };
    };
  };
}
