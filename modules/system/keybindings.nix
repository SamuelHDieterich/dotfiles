# Shared launch and trigger keybindings: the shared set says which key runs an action, the host says which tool answers it.
# Tool modules register providers; compositor modules render `keybindings.binds` into their own bind syntax.
let
  module =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    let
      inherit (lib) mkOption;
      cfg = config.keybindings;

      modifiers = [
        "super"
        "shift"
        "ctrl"
        "alt"
      ];

      # Key parsing

      # "Mod+Shift+E" -> { mods = [ "super" "shift" ]; key = "E"; }; the key keeps its case because it is an XKB keysym
      parseKey =
        spec:
        let
          tokens = map lib.trim (lib.splitString "+" spec);
          resolve = token: if token == "mod" then cfg.mod else token;
          modTokens = map (token: resolve (lib.toLower token)) (lib.init tokens);
        in
        {
          mods = lib.unique (builtins.filter (token: builtins.elem token modifiers) modTokens);
          unknown = builtins.filter (token: !builtins.elem token modifiers) modTokens;
          key = lib.last tokens;
        };

      # Resolution: a raw command wins over the selected provider

      selectedProvider =
        name: action:
        if action.provider == null then null else cfg.providers.${name}.${action.provider} or null;

      resolvedCommand =
        name: action:
        if action.command != null then action.command else (selectedProvider name action).command or null;

      commands = lib.filterAttrs (_: command: command != null) (lib.mapAttrs resolvedCommand cfg.actions);

      binds = lib.concatLists (
        lib.mapAttrsToList (
          name: action:
          lib.optionals (commands ? ${name}) (
            map (
              spec:
              let
                parsed = parseKey spec;
              in
              {
                action = name;
                inherit (parsed) mods key;
                command = commands.${name};
                inherit (action) locked repeat;
              }
            ) action.keys
          )
        ) cfg.actions
      );

      # Checks

      # Compositors match keysyms case-insensitively, so "Mod+e" and "Super+E" collide
      bindsByKey = lib.groupBy (
        bind: lib.concatStringsSep "+" (lib.sort lib.lessThan bind.mods ++ [ (lib.toLower bind.key) ])
      ) binds;

      actionAssertions = lib.concatLists (
        lib.mapAttrsToList (
          name: action:
          let
            registered = builtins.attrNames (cfg.providers.${name} or { });
            command = resolvedCommand name action;
          in
          map (spec: {
            assertion = (parseKey spec).unknown == [ ];
            message = "keybindings.actions.${name}: unknown modifier ${builtins.toJSON (parseKey spec).unknown} in \"${spec}\"; use Mod, Super, Shift, Ctrl or Alt";
          }) action.keys
          ++ [
            {
              assertion = action.command != null || action.provider != null;
              message = "keybindings.actions.${name} has neither a provider nor a command";
            }
            {
              assertion = action.command != null || action.provider == null || command != null;
              message = "keybindings.actions.${name}.provider = \"${toString action.provider}\" is not registered; registered providers: ${builtins.toJSON registered}";
            }
            {
              # Bind lines are comma-separated, so a comma would silently cut the command short
              assertion = action.keys == [ ] || command == null || !lib.hasInfix "," command;
              message = "keybindings.actions.${name}: the command contains a comma, which breaks the bind syntax: ${toString command}";
            }
          ]
        ) cfg.actions
      );

      duplicateAssertions = lib.mapAttrsToList (key: group: {
        assertion = builtins.length group == 1;
        message = "keybindings: actions ${
          lib.concatMapStringsSep ", " (bind: bind.action) group
        } are all bound to ${key}";
      }) bindsByKey;

      preferAssertions = map (provider: {
        assertion = lib.any (registered: registered ? ${provider}) (builtins.attrValues cfg.providers);
        message = "keybindings.prefer: no action has a provider named \"${provider}\"; is its module imported?";
      }) cfg.prefer;

      # Types

      actionType =
        with lib.types;
        submodule {
          options = {
            keys = mkOption {
              type = coercedTo str (key: [ key ]) (listOf str);
              default = [ ];
              description = "Key combinations such as \"Mod+Shift+E\": modifiers Mod, Super, Shift, Ctrl or Alt, then an XKB keysym.";
            };
            provider = mkOption {
              type = nullOr str;
              default = null;
              description = "The registered provider (keybindings.providers.<action>.<name>) that answers this action.";
            };
            command = mkOption {
              type = nullOr str;
              default = null;
              description = "A raw command that replaces the provider's.";
            };
            packages = mkOption {
              type = listOf package;
              default = [ ];
              description = "Packages installed for a raw command.";
            };
            locked = mkOption {
              type = bool;
              default = false;
              description = "Whether the bind also works while the screen is locked.";
            };
            repeat = mkOption {
              type = bool;
              default = false;
              description = "Whether the bind repeats while the key is held.";
            };
            description = mkOption {
              type = str;
              description = "What the action does.";
            };
          };
        };

      providerType =
        with lib.types;
        submodule {
          options = {
            command = mkOption {
              type = str;
              description = "The command that answers the action.";
            };
            packages = mkOption {
              type = listOf package;
              default = [ ];
              description = "Packages installed when this provider is selected.";
            };
          };
        };

      bindType =
        with lib.types;
        submodule {
          options = {
            action = mkOption { type = str; };
            mods = mkOption { type = listOf (enum modifiers); };
            key = mkOption { type = str; };
            command = mkOption { type = str; };
            locked = mkOption { type = bool; };
            repeat = mkOption { type = bool; };
          };
        };

      # Registration helper, exposed to tool modules as config.lib.keybindings.mkProvider.
      # Written provider-first, stored action-first:
      #   mkProvider "rofi" { packages = [ rofi ]; actions.launcher = "rofi -show drun"; }
      #   => { launcher.rofi = { command = "rofi -show drun"; packages = [ rofi ]; }; }
      # An action may also be { command; packages; } when only that action needs a package.
      mkProvider =
        name:
        {
          packages ? [ ],
          actions,
        }:
        lib.mapAttrs (
          _: answer:
          let
            entry = if builtins.isString answer then { command = answer; } else answer;
          in
          {
            # The whole entry goes through the provider type, so a misspelled key fails at its option path
            ${name} = entry // {
              packages = packages ++ entry.packages or [ ];
            };
          }
        ) actions;
    in
    {
      options.keybindings = with lib.types; {
        mod = mkOption {
          type = enum [
            "super"
            "alt"
          ];
          default = "super";
          description = "The modifier that `Mod` stands for in keys.";
        };
        actions = mkOption {
          type = attrsOf actionType;
          default = { };
          description = "Launch and trigger actions, by name.";
        };
        providers = mkOption {
          type = attrsOf (attrsOf providerType);
          default = { };
          description = "Tools that can answer each action: providers.<action>.<provider>. Register with config.lib.keybindings.mkProvider.";
        };
        prefer = mkOption {
          type = listOf str;
          default = [ ];
          example = [
            "noctalia"
            "rofi"
          ];
          description = "Providers that answer every action they register; for each action the first listed provider that registers it wins. Beats the shared and compositor defaults; a host's own actions.<name>.provider still wins.";
        };
        commands = mkOption {
          type = attrsOf str;
          readOnly = true;
          description = "The resolved command of every action.";
        };
        binds = mkOption {
          type = listOf bindType;
          readOnly = true;
          description = "One entry per key of every resolved action, for compositor modules to render.";
        };
      };

      config = {
        keybindings = {
          inherit commands binds;

          # prefer sits above a compositor's mkDefault (1000) and below a host's plain value (100)
          actions = lib.mapAttrs (
            name: registered:
            let
              preferred = lib.findFirst (provider: registered ? ${provider}) null cfg.prefer;
            in
            lib.mkIf (preferred != null) { provider = lib.mkOverride 900 preferred; }
          ) cfg.providers;

          # Plain apps with no module of their own
          providers =
            let
              # Named apart from the packages so `with pkgs;` below still finds the packages
              brightnessctlExe = lib.getExe pkgs.brightnessctl;
              wpctlExe = lib.getExe' pkgs.wireplumber "wpctl";
              playerctlExe = lib.getExe pkgs.playerctl;
            in
            lib.mkMerge [
              (mkProvider "thunar" {
                packages = with pkgs; [
                  thunar # File manager
                ];
                actions.fileManager = lib.getExe pkgs.thunar;
              })
              (mkProvider "firefox" {
                packages = with pkgs; [
                  firefox # Web browser
                ];
                actions.browser = lib.getExe pkgs.firefox;
              })
              (mkProvider "vscode" {
                packages = with pkgs; [
                  vscode # Visual Studio Code
                ];
                actions.editor = lib.getExe pkgs.vscode;
              })
              (mkProvider "keepassxc" {
                packages = with pkgs; [
                  keepassxc # Password manager
                ];
                actions.passwords = lib.getExe pkgs.keepassxc;
              })
              (mkProvider "hyprpicker" {
                packages = with pkgs; [
                  hyprpicker # Color picker
                ];
                actions.colorPicker = "${lib.getExe pkgs.hyprpicker} -a";
              })
              # loginctl ships with systemd, which is always on PATH
              (mkProvider "loginctl" {
                actions.lock = "loginctl lock-session";
              })
              (mkProvider "brightnessctl" {
                packages = with pkgs; [
                  brightnessctl # Backlight control
                ];
                actions = {
                  brightnessUp = "${brightnessctlExe} s +2%";
                  brightnessDown = "${brightnessctlExe} s 2%-";
                  brightnessMax = "${brightnessctlExe} s 100%";
                  brightnessMin = "${brightnessctlExe} s 0%";
                };
              })
              (mkProvider "wpctl" {
                packages = with pkgs; [
                  wireplumber # PipeWire session manager, ships wpctl
                ];
                actions = {
                  volumeUp = "${wpctlExe} set-volume @DEFAULT_SINK@ 5%+";
                  volumeDown = "${wpctlExe} set-volume @DEFAULT_SINK@ 5%-";
                  volumeMute = "${wpctlExe} set-mute @DEFAULT_SINK@ toggle";
                  micMute = "${wpctlExe} set-mute @DEFAULT_SOURCE@ toggle";
                };
              })
              (mkProvider "playerctl" {
                packages = with pkgs; [
                  playerctl # MPRIS media control
                ];
                actions = {
                  mediaNext = "${playerctlExe} next";
                  mediaPlay = "${playerctlExe} play-pause";
                  mediaPrev = "${playerctlExe} previous";
                };
              })
            ];
        };

        lib.keybindings = { inherit mkProvider; };

        # Only the selected providers are installed
        home.packages = lib.concatLists (
          lib.mapAttrsToList (
            name: action:
            if action.command != null then action.packages else (selectedProvider name action).packages or [ ]
          ) cfg.actions
        );

        assertions = actionAssertions ++ duplicateAssertions ++ preferAssertions;
      };
    };

  schema = {
    key = "keybindings";
    imports = [ module ];
  };

  # The shared key set; compositor modules import it, tool modules only need the schema above
  defaults =
    { lib, ... }:
    let
      action = keys: provider: description: { inherit keys provider description; };
      locked = {
        locked = true;
      };
      repeat = {
        repeat = true;
      };

      # Below mkDefault so a compositor and a host both win, above the submodule's own null defaults (1500) so they don't clash
      shared = lib.mapAttrs (_: lib.mapAttrs (_: lib.mkOverride 1200));
    in
    {
      keybindings.actions = shared {
        # Applications
        terminal = action "Mod+Return" "foot" "Terminal emulator";
        fileManager = action "Mod+E" "thunar" "Graphical file manager";
        browser = action "Mod+B" "firefox" "Web browser";
        editor = action "Mod+V" "vscode" "Graphical text editor";
        passwords = action "Mod+K" "keepassxc" "Password manager";

        # Launchers and pickers
        launcher = action "Mod+A" "rofi" "Application launcher";
        run = action "Mod+R" "rofi" "Run a command";
        emoji = action "Mod+period" "rofi" "Emoji picker";
        colorPicker = action "Mod+P" "hyprpicker" "Color picker";
        # No key: tools that need a picker read keybindings.commands.dmenu
        dmenu = action [ ] "rofi" "dmenu-style menu for other tools";

        # Session
        lock = action "Mod+L" "loginctl" "Lock the screen";

        # Screenshots; a provider without separate modes registers only screenshotRegion
        screenshotRegion = action [ "Print" "Mod+S" ] "msnap" "Screenshot of a region";
        screenshotWindow = action [ "Shift+Print" "Mod+Shift+S" ] "msnap" "Screenshot of the active window";
        screenshotScreen = action [ "Alt+Print" "Mod+Alt+S" ] "msnap" "Screenshot of the whole screen";

        # Brightness
        brightnessUp =
          action "XF86MonBrightnessUp" "brightnessctl" "Raise the brightness" // locked // repeat;
        brightnessDown =
          action "XF86MonBrightnessDown" "brightnessctl" "Lower the brightness" // locked // repeat;
        brightnessMax = action "Shift+XF86MonBrightnessUp" "brightnessctl" "Full brightness" // locked;
        brightnessMin = action "Shift+XF86MonBrightnessDown" "brightnessctl" "Lowest brightness" // locked;

        # Volume
        volumeUp = action "XF86AudioRaiseVolume" "wpctl" "Raise the volume" // locked // repeat;
        volumeDown = action "XF86AudioLowerVolume" "wpctl" "Lower the volume" // locked // repeat;
        volumeMute = action "XF86AudioMute" "wpctl" "Mute the speakers" // locked;
        micMute = action "Shift+XF86AudioMute" "wpctl" "Mute the microphone" // locked;

        # Media
        mediaNext = action "XF86AudioNext" "playerctl" "Next track" // locked;
        mediaPlay = action "XF86AudioPlay" "playerctl" "Play or pause" // locked;
        mediaPrev = action "XF86AudioPrev" "playerctl" "Previous track" // locked;
      };
    };
in
{
  # Several modules import these; the keys make the module system load each only once
  flake.homeModules.keybindings = schema;
  flake.homeModules.keybindingDefaults = {
    key = "keybindingDefaults";
    imports = [
      schema
      defaults
    ];
  };
}
