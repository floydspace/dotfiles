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
      # Let devenv manage Node inside its shells.
      if [[ -z "''${DEVENV_ROOT:-}" ]]; then
        # --use-on-cd: switch on cd, reverts to default outside version-file dirs
        # --version-file-strategy=recursive: look in parent dirs for .nvmrc/.node-version
        eval "$(fnm env --use-on-cd --version-file-strategy=recursive)"
      fi
      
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
