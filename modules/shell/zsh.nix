{
  # Home-manager runs compinit and starship draws the prompt, so /etc/zshrc skips both
  flake.nixosModules.zsh =
    { config, lib, ... }:
    {
      programs.zsh = lib.mkIf config.programs.zsh.enable {
        enableGlobalCompInit = false;
        promptInit = "";
      };
    };

  flake.homeModules.zsh =
    { config, lib, ... }:
    with lib;
    {
      programs.zsh = {
        enable = mkDefault false;
        autocd = true;
        dotDir = "${config.xdg.configHome}/zsh";

        enableCompletion = true;
        # compinit won't create the dump's directory, and an unsaved dump is rebuilt on every start
        completionInit = ''
          [[ -d "${config.xdg.cacheHome}/zsh" ]] || mkdir -p "${config.xdg.cacheHome}/zsh"
          autoload -U compinit && compinit -d "${config.xdg.cacheHome}/zsh/zcompdump-$ZSH_VERSION"
        '';
        autosuggestion.enable = true;
        syntaxHighlighting.enable = true;

        # Get a Keystroke: CTRL+V + <key combination>
        initContent = lib.strings.concatStringsSep "\n" [
          # Copy current buffer to clipboard
          "cmd_to_clip () { wl-copy -n <<< $BUFFER }"
          "zle -N cmd_to_clip"
          "bindkey '^Y' cmd_to_clip"
          # Autocomplete: accept next word
          "bindkey '^[[Z' forward-word"
          "bindkey '^[[1;5C' forward-word"
          "bindkey '^[[1;5D' backward-word"
          # Nix develop alias
          ''
            nix() {
              if [[ $1 == 'develop' ]]; then
                shift
                command nix develop -c $SHELL "$@"
              else
                command nix "$@"
              fi
            }
          ''
        ];

        history = {
          size = 10000;
          path = "${config.xdg.dataHome}/zsh/history";
        };
      };
    };
}
