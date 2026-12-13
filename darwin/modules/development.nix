#
#  Development Tools Configuration
#  FNM, Pyenv, SDKMAN, Bun, Docker, OpenCode, Rust
#
#  flake.nix
#   └─ ./darwin
#       ├─ darwin-configuration.nix
#       └─ ./modules
#           ├─ default.nix
#           └─ development.nix *
#

{ pkgs, vars, ... }:

{
  home-manager.users.${vars.user} = {
    home.packages = with pkgs; [
      fnm     # Fast Node Manager
      rustup  # Rust toolchain manager
      zig     # Zig programming language
    ];
    
    programs.zsh.initContent = ''
      # FNM (Fast Node Manager)
      # --use-on-cd: switch on cd, reverts to default outside version-file dirs
      # --version-file-strategy=recursive: look in parent dirs for .nvmrc/.node-version
      eval "$(fnm env --use-on-cd --version-file-strategy=recursive)"
      
      # Pyenv initialization
      export PYENV_ROOT="$HOME/.pyenv"
      command -v pyenv >/dev/null || export PATH="$PYENV_ROOT/bin:$PATH"
      eval "$(pyenv init --path)"
      eval "$(pyenv virtualenv-init -)"
      
      # Bun completions
      [ -s "$HOME/.bun/_bun" ] && source "$HOME/.bun/_bun"
      
      # GHCup (Haskell toolchain) - lazy loaded for faster startup
      export GHCUP_INSTALL_BASE_PREFIX="$HOME"
      ghcup() {
        if [[ -f "$HOME/.ghcup/env" ]]; then
          source "$HOME/.ghcup/env"
          unfunction ghcup
          ghcup "$@"
        fi
      }
      ghci() {
        if [[ -f "$HOME/.ghcup/env" ]]; then
          source "$HOME/.ghcup/env"
          unfunction ghcup ghci
          ghci "$@"
        fi
      }
      
      # Docker CLI completions
      fpath=($HOME/.docker/completions $fpath)
      
      # OpenCode completions
      #compdef opencode
      _opencode_yargs_completions() {
        local reply
        local si=$IFS
        IFS=$'\n' reply=($(COMP_CWORD="$((CURRENT-1))" COMP_LINE="$BUFFER" COMP_POINT="$CURSOR" opencode --get-yargs-completions "''${words[@]}"))
        IFS=$si
        if [[ ''${#reply} -gt 0 ]]; then
          _describe 'values' reply
        else
          _default
        fi
      }
      if [[ "''${zsh_eval_context[-1]}" == "loadautofunc" ]]; then
        _opencode_yargs_completions "$@"
      else
        compdef _opencode_yargs_completions opencode
      fi
      
      # SDKMAN initialization (must be at the end)
      export SDKMAN_DIR="$HOME/.sdkman"
      [[ -s "$HOME/.sdkman/bin/sdkman-init.sh" ]] && source "$HOME/.sdkman/bin/sdkman-init.sh"
    '';

    programs.worktrunk = {
      enable = true;
      enableZshIntegration = true;
    };
  };
}
