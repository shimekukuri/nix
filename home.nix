{ config, pkgs, inputs, ... }:

{
  home.username = "james";
  home.homeDirectory = "/home/james";
  home.stateVersion = "24.11";

  # Wallpaper file (put your wallpaper.jpg in the same directory as home.nix)
  home.file.".config/wallpaper.jpg".source = ./wallpaper.jpg;

  # Let Home Manager manage itself
  programs.home-manager.enable = true;

  # Packages
  home.packages = with pkgs; [
    # Terminal backup
    alacritty

    # Development
    # Zig and ZLS from master branches via flake inputs
    inputs.zig-overlay.packages.${pkgs.system}.master
    inputs.zls.packages.${pkgs.system}.default

    # Other dev tools
    gcc
    cmake
    gnumake
    git-credential-manager  # For HTTPS git authentication

    # Wayland tools
    dunst
    swww
    swaylock
    swayidle
    wl-clipboard
    grim
    slurp
    wf-recorder
    # wlogout is installed by programs.wlogout, not needed here

    # File managers
    thunar
    ranger

    # Browsers
    firefox

    # Communication
    vesktop  # Discord client with better Wayland support + Vencord

    # Emulators
    pcsx2         # PlayStation 2 emulator
    cemu          # Wii U emulator
    dolphin-emu   # GameCube/Wii emulator
    mupen64plus   # N64 emulator
    retroarch     # Multi-system emulator (for Beetle PSX - PS1)

    # Tools
    htop
    btop
    ripgrep
    fd
    eza
    bat
    fzf

    # Network
    networkmanagerapplet

    # Audio
    pavucontrol

    # Bluetooth
    blueman  # Bluetooth manager with system tray

    # System monitoring
    mission-center  # Modern system monitor (GPU, CPU, RAM, Disk, Network)

    # Notifications
    libnotify

    # Screenshots
    swappy

    # AMD GPU monitoring
    radeontop
    lm_sensors

    # Vulkan tools
    vulkan-tools
    glxinfo

    # Gaming tools
    gamemode  # Optimize system for gaming
  ];

  # Neovim - using your custom config
  programs.neovim = {
    enable = true;
    defaultEditor = true;
    viAlias = true;
    vimAlias = true;

    # Add packages available to Neovim
    extraPackages = with pkgs; [
      # Language servers (add others you need)
      lua-language-server
      nil # Nix LSP

      # Tools
      ripgrep
      fd
      tree-sitter
    ];
  };

  # Your Neovim config directory will be at ~/.config/nvim
  # ZLS will be available in PATH automatically
  # No need to specify paths in Neovim - just use 'zls' as the command

  # Ghostty terminal configuration
  programs.ghostty = {
    enable = true;
    settings = {
      # Font
      font-family = "JetBrainsMono Nerd Font";
      font-size = 12;  # Base size - Hyprland's 1.5x scaling will make this 18pt

      # Theme - Catppuccin Mocha
      theme = "catppuccin-mocha";

      # Window
      window-padding-x = 10;
      window-padding-y = 10;
      window-decoration = false;

      # Shell integration
      shell-integration = true;
      shell-integration-features = "cursor,sudo,title";

      # Performance
      gtk-single-instance = false;

      # Cursor
      cursor-style = "block";
      cursor-style-blink = false;

      # Background
      background-opacity = 0.95;
      background-blur-radius = 20;
    };
  };

  # Rofi configuration - Hyde-style
  programs.rofi = {
    enable = true;
    package = pkgs.rofi-wayland;
    terminal = "${pkgs.ghostty}/bin/ghostty";

    extraConfig = {
      modi = "drun,run,filebrowser";
      show-icons = true;
      display-drun = "";
      display-run = "";
      display-filebrowser = "";
      drun-display-format = "{name}";
      window-format = "{w} · {c} · {t}";

      # Hyde-like behavior
      hover-select = true;
      me-select-entry = "";
      me-accept-entry = "MousePrimary";
    };

    theme = let
      inherit (config.lib.formats.rasi) mkLiteral;
    in {
      "*" = {
        bg0 = mkLiteral "#1e1e2eE6";
        bg1 = mkLiteral "#313244";
        bg2 = mkLiteral "#45475a";
        bg3 = mkLiteral "#585b70";
        fg0 = mkLiteral "#cdd6f4";
        fg1 = mkLiteral "#bac2de";
        accent = mkLiteral "#89b4fa";
        urgent = mkLiteral "#f38ba8";

        background-color = mkLiteral "transparent";
        text-color = mkLiteral "@fg0";

        margin = 0;
        padding = 0;
        spacing = 0;
      };

      window = {
        background-color = mkLiteral "@bg0";
        location = mkLiteral "center";
        width = 640;
        border-radius = 12;
        border = 2;
        border-color = mkLiteral "@accent";
      };

      inputbar = {
        padding = mkLiteral "12px";
        spacing = mkLiteral "12px";
        children = mkLiteral "[icon-search, entry]";
        background-color = mkLiteral "@bg1";
        border-radius = mkLiteral "8px";
        margin = mkLiteral "12px";
      };

      icon-search = {
        expand = false;
        filename = "search";
        size = 24;
      };

      entry = {
        placeholder = "Search...";
        placeholder-color = mkLiteral "@bg3";
      };

      message = {
        margin = mkLiteral "12px 0 0";
        border-radius = mkLiteral "8px";
        border-color = mkLiteral "@bg2";
        background-color = mkLiteral "@bg2";
      };

      textbox = {
        padding = mkLiteral "8px 12px";
      };

      listview = {
        background-color = mkLiteral "transparent";
        margin = mkLiteral "0 12px 12px";
        lines = 8;
        columns = 1;
        fixed-height = false;
        scrollbar = false;
      };

      element = {
        padding = mkLiteral "8px 12px";
        spacing = mkLiteral "12px";
        border-radius = mkLiteral "8px";
      };

      "element normal normal" = {
        text-color = mkLiteral "@fg1";
      };

      "element selected normal" = {
        background-color = mkLiteral "@accent";
        text-color = mkLiteral "@bg0";
      };

      "element alternate normal" = {
        text-color = mkLiteral "@fg1";
      };

      "element-icon" = {
        size = 32;
        vertical-align = mkLiteral "0.5";
      };

      "element-text" = {
        text-color = mkLiteral "inherit";
        vertical-align = mkLiteral "0.5";
      };
    };
  };

  # Zsh configuration
  programs.zsh = {
    enable = true;
    enableCompletion = true;
    autosuggestion.enable = true;
    syntaxHighlighting.enable = true;

    shellAliases = {
      ll = "eza -l";
      la = "eza -la";
      ".." = "cd ..";
      rebuild = "sudo nixos-rebuild switch --flake .#nixos";
    };

    initExtra = ''
      # Minimal prompt with icon and arrow
      PROMPT='󰣇 %~ ❯ '

      # fzf keybindings
      source ${pkgs.fzf}/share/fzf/key-bindings.zsh
      source ${pkgs.fzf}/share/fzf/completion.zsh

      # fzf configuration
      export FZF_DEFAULT_OPTS="--height 40% --layout=reverse --border --preview 'bat --color=always --style=numbers --line-range=:500 {}' 2>/dev/null"
      export FZF_CTRL_R_OPTS="--preview 'echo {}' --preview-window down:3:hidden:wrap --bind '?:toggle-preview'"

      # Better history
      HISTSIZE=10000
      SAVEHIST=10000
      setopt SHARE_HISTORY
    '';
  };

  # Git configuration
  programs.git = {
    enable = true;
    userName = "James";  # Your display name in commits
    userEmail = "jhutchinson192390@gmail.com";  # UPDATE: Email used for GitHub/Codeberg

    extraConfig = {
      init.defaultBranch = "main";
      pull.rebase = false;
      credential.helper = "manager";  # Use Git Credential Manager

      # URL rewrites for easier cloning
      url."git@github.com:".insteadOf = "gh:";
      url."git@codeberg.org:".insteadOf = "cb:";
    };
  };

  # SSH configuration for multiple git hosts
  programs.ssh = {
    enable = true;
    addKeysToAgent = "yes";

    matchBlocks = {
      "github.com" = {
        hostname = "github.com";
        user = "git";
        identityFile = "~/.ssh/id_ed25519";  # Or separate key if you want
      };

      "codeberg.org" = {
        hostname = "codeberg.org";
        user = "git";
        identityFile = "~/.ssh/id_ed25519";  # Or separate key if you want
      };
    };
  };

  # SSH agent service
  services.ssh-agent.enable = true;

  # Bash configuration (backup shell)
  programs.bash = {
    enable = true;
  };

  # Hyprland configuration
  wayland.windowManager.hyprland = {
    enable = true;
    # Using stable version from nixpkgs unstable - tested and reliable
    xwayland.enable = true;

    settings = {
      "$mod" = "SUPER";
      "$terminal" = "ghostty";
      "$menu" = "rofi -show drun";

      # Monitor configuration - 8K @ 240Hz with 1.5x scaling
      # IMPORTANT: Run 'hyprctl monitors' to find your actual port name
      # Common names: DP-1, DP-2, DP-3, DP-4, HDMI-A-1
      # Replace DP-4 with your actual port!
      monitor = "DP-4,7680x2160@240,0x0,1.5";

      exec-once = [
        "dunst"
        "swww init"
        "swww img $(find ~/Pictures/Wallpapers -type f | shuf -n 1)"  # Random wallpaper
      ];

      input = {
        kb_layout = "us";
        follow_mouse = 1;
        touchpad = {
          natural_scroll = true;
        };
        sensitivity = 0;
      };

      general = {
        gaps_in = 5;
        gaps_out = 10;
        border_size = 2;
        "col.active_border" = "rgba(33ccffee) rgba(00ff99ee) 45deg";
        "col.inactive_border" = "rgba(595959aa)";
        layout = "dwindle";
      };

      decoration = {
        rounding = 8;
        blur = {
          enabled = true;
          size = 3;
          passes = 1;
        };
        drop_shadow = true;
        shadow_range = 4;
        shadow_render_power = 3;
        "col.shadow" = "rgba(1a1a1aee)";
      };

      animations = {
        enabled = true;
        bezier = "myBezier, 0.05, 0.9, 0.1, 1.05";
        animation = [
          "windows, 1, 7, myBezier"
          "windowsOut, 1, 7, default, popin 80%"
          "border, 1, 10, default"
          "borderangle, 1, 8, default"
          "fade, 1, 7, default"
          "workspaces, 1, 6, default"
        ];
      };

      dwindle = {
        pseudotile = true;
        preserve_split = true;
      };

      gestures = {
        workspace_swipe = true;
      };

      # Keybindings
      bind = [
        "$mod, T, exec, $terminal"  # Super+T opens terminal
        "$mod, Q, killactive,"
        "$mod, M, exit,"
        "$mod, E, exec, thunar"
        "$mod, V, togglefloating,"
        "$mod, Space, exec, $menu"  # Super+Space opens rofi
        "$mod, P, pseudo,"
        "$mod, J, togglesplit,"
        "ALT, Return, fullscreen,"  # Alt+Enter toggles fullscreen
        "$mod, Backspace, exec, wlogout"  # Super+Backspace opens power menu

        # Move focus with vim keys
        "$mod, H, movefocus, l"  # Super+H focus left
        "$mod, L, movefocus, r"  # Super+L focus right
        "$mod, K, movefocus, u"  # Super+K focus up
        "$mod, J, movefocus, d"  # Super+J focus down

        # Also keep arrow keys for focus
        "$mod, left, movefocus, l"
        "$mod, right, movefocus, r"
        "$mod, up, movefocus, u"
        "$mod, down, movefocus, d"

        # Switch workspaces
        "$mod, 1, workspace, 1"
        "$mod, 2, workspace, 2"
        "$mod, 3, workspace, 3"
        "$mod, 4, workspace, 4"
        "$mod, 5, workspace, 5"
        "$mod, 6, workspace, 6"
        "$mod, 7, workspace, 7"
        "$mod, 8, workspace, 8"
        "$mod, 9, workspace, 9"
        "$mod, 0, workspace, 10"

        # Move to workspace
        "$mod SHIFT, 1, movetoworkspace, 1"
        "$mod SHIFT, 2, movetoworkspace, 2"
        "$mod SHIFT, 3, movetoworkspace, 3"
        "$mod SHIFT, 4, movetoworkspace, 4"
        "$mod SHIFT, 5, movetoworkspace, 5"
        "$mod SHIFT, 6, movetoworkspace, 6"
        "$mod SHIFT, 7, movetoworkspace, 7"
        "$mod SHIFT, 8, movetoworkspace, 8"
        "$mod SHIFT, 9, movetoworkspace, 9"
        "$mod SHIFT, 0, movetoworkspace, 10"

        # Screenshot
        ", Print, exec, grim -g \"$(slurp)\" - | swappy -f -"

        # Change wallpaper
        "$mod, W, exec, swww img $(find ~/Pictures/Wallpapers -type f | shuf -n 1) --transition-type fade"

        # Screen lock
        "$mod, L, exec, swaylock"
      ];

      bindm = [
        "$mod, mouse:272, movewindow"
        "$mod, mouse:273, resizewindow"
      ];
    };
  };

  # Dunst notification daemon configuration
  services.dunst = {
    enable = true;
    settings = {
      global = {
        font = "JetBrainsMono Nerd Font 10";
        markup = "full";
        format = "<b>%s</b>\n%b";
        sort = true;
        alignment = "left";
        show_age_threshold = 60;
        word_wrap = true;
        ignore_newline = false;
        stack_duplicates = true;
        hide_duplicate_count = false;
        show_indicators = true;
        icon_position = "left";
        max_icon_size = 32;
        sticky_history = true;
        history_length = 20;
        browser = "firefox";
        always_run_script = true;
        title = "Dunst";
        class = "Dunst";
        corner_radius = 8;
        timeout = 5;
      };

      urgency_low = {
        background = "#1e1e2e";
        foreground = "#cdd6f4";
        timeout = 10;
      };

      urgency_normal = {
        background = "#1e1e2e";
        foreground = "#cdd6f4";
        timeout = 10;
      };

      urgency_critical = {
        background = "#1e1e2e";
        foreground = "#f38ba8";
        frame_color = "#f38ba8";
        timeout = 0;
      };
    };
  };
}
