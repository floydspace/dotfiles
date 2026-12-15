# AGENTS.md - Dotfiles Repository Guide

This is a **Nix-based system configuration repository** using flakes. It manages a macOS
machine with `nix-darwin` and a Mac mini running NixOS, with `home-manager` as a system module.
All configuration is declarative using the Nix expression language.

## Critical Rules

- **NEVER run any `switch` command.** Do not run `make switch`, `nh os switch`,
  `nh darwin switch`, `nixos-rebuild switch`, `darwin-rebuild switch`, or any
  equivalent command that builds and activates a configuration. This rule
  overrides every other instruction in this file that suggests applying or
  activating a configuration. Only edit configuration files and validate with
  `make check` and `make dry`. The user applies changes themselves.

## Repository Structure

```
.dotfiles/
├── flake.nix                      # Inputs, shared `vars`, outputs (entry point)
├── flake.lock                     # Locked dependency versions
├── Makefile                       # make switch / dry / check / update / clean
├── darwin/                        # macOS hosts
│   ├── default.nix                # mkHost + host definitions (MacBookM2Pro; MacMini disabled)
│   ├── darwin-configuration.nix   # Shared darwin config (fonts, zsh, homebrew, nix)
│   ├── m2pro.nix                  # MacBook M2 Pro specific packages/settings
│   ├── mini.nix                   # Old Intel Mac mini (disabled, now runs NixOS)
│   └── modules/                   # Darwin modules (alacritty, iterm2, kitty, shell, ...)
├── hosts/                         # NixOS hosts
│   ├── default.nix                # mkHost + host definitions (mini)
│   ├── configuration.nix          # Shared NixOS config (flakes, zsh, user, home-manager)
│   └── mini/
│       ├── default.nix            # Mini specific settings (boot, ssh, firewall, imports)
│       └── hardware-configuration.nix
└── modules/                       # NixOS modules, each folder has a default.nix import list
    ├── desktops/                  # gnome.nix, virtualisation/ (haos, docker)
    ├── programs/                  # packages.nix
    └── services/                  # vpn.nix, samba.nix
```

The layout follows [MatthiasBenaets/nix-config](https://github.com/MatthiasBenaets/nix-config).

### Hosts

| Host | OS | Flake output | nixpkgs |
| --- | --- | --- | --- |
| MacBook M2 Pro | macOS (aarch64-darwin) | `darwinConfigurations.MacBookM2Pro` | unstable |
| Mac mini | NixOS (x86_64-linux) | `nixosConfigurations.mini` | stable (`nixos-26.05`) |

- `nixpkgs` follows `nixos-unstable`. Hosts use it by default.
- `mkHost` in `hosts/default.nix` accepts `pkgsInput` and `hmInput` to pin a host to another release
  (the mini uses `inputs.nixpkgs-stable` and `inputs.home-manager-stable`).
- The old Intel `MacMini` darwin profile is commented out in `darwin/default.nix`.

## Build/Apply Commands

### Daily use (`make`)

`make` detects the platform (macOS -> `nh darwin`, Linux -> `nh os`) and uses
[nh](https://github.com/nix-community/nh). `nh` reads the flake and host from `NH_DARWIN_FLAKE`
(`darwin/m2pro.nix`) or `NH_OS_FLAKE` (`hosts/mini/default.nix`).

```bash
make            # list targets
make dry        # preview what a switch would change
make switch     # apply the configuration for this machine
make rollback   # switch back to the previous generation
make check      # nix flake check --no-build (evaluates all hosts)
make update     # update all flake inputs (or: make update CHANNEL=nixpkgs)
make clean      # remove old generations, keep the last 5
```

The variables only reach shells started after the first rebuild. If `NH_*_FLAKE` is empty, open a
new session (on NixOS also `unset __NIXOS_SET_ENVIRONMENT_DONE; source /etc/set-environment`, or
restart the VS Code server).

### Initial Installation
```bash
# Set custom certificate (if needed for corporate networks)
export NIX_INSTALLER_SSL_CERT_FILE=/path/to/your/certificate.pem

# Install Nix with Determinate Systems installer
curl --proto '=https' --tlsv1.2 -sSf -L https://install.determinate.systems/nix | sh -s -- install

# Install nix-darwin with flake
nix run nix-darwin -- switch --flake ".#MacBookM2Pro"

# NixOS mini (first rebuild, before NH_OS_FLAKE exists)
sudo nixos-rebuild switch --flake "/etc/nixos#mini"
```

### Plain commands (without make)
```bash
darwin-rebuild switch --flake ".#MacBookM2Pro"
sudo nixos-rebuild switch --flake ".#mini"
sudo nixos-rebuild dry-activate --flake ".#mini"   # dry run on NixOS
nix flake update
nix-collect-garbage -d  # Delete old generations and unused packages
```

## Testing

There are no automated tests for this repository. Validation is done through:
1. `make check` (`nix flake check --no-build`) evaluates every host
2. `make dry` shows the package diff before applying
3. Manual verification after applying configurations
4. Flake lock ensures reproducible builds

Run `make check` before committing.

## Code Style Guidelines

### File Structure
- All files use **2-space indentation** (no tabs)
- Files are named with **kebab-case** (e.g., `darwin-configuration.nix`)
- Attribute names use **camelCase** (e.g., `darwinConfigurations`)
- Variable names use **lowercase** (e.g., `vars`, `pkgs`)

### File Headers
Each `.nix` file should include a header showing its place in the hierarchy:
```nix
#
#  <Description of file purpose>
#
#  flake.nix
#   └─ ./hosts
#       ├─ default.nix
#       └─ <current-file.nix> *
#
```

### Nix Syntax
- **Imports**: Use relative paths (e.g., `import ./modules`); `default.nix` files in `modules/` return a list of files
- **Inputs**: Reference flake inputs as `inputs.<name>` (e.g., `inputs.darwin.lib.darwinSystem`), and pass only `inputs` and `vars` from `flake.nix`
- **String literals**: Use double quotes `"` for simple strings, single quotes `'` for multi-line config blocks (TOML, YAML)
- **Comments**:
  - Use `#` for inline comments explaining why packages/configs are disabled
  - Document workarounds (e.g., `# git # There is some issue with OpenSSL when pushing to github`)
- **Attribute sets**: Align opening braces and indent consistently
- **Lists**: Use vertical alignment for readability when lists are long

### Package Management
- **Nix packages** (`environment.systemPackages`): For core CLI tools and development tools
- **Homebrew brews** (`homebrew.brews`): For tools with issues in Nix (git, direnv) or macOS-specific tools
- **Homebrew casks** (`homebrew.casks`): For GUI applications
- **Mac App Store** (`homebrew.masApps`): For commercial apps (use app ID numbers)
- Unfree packages are allowed through `nixpkgs.config.allowUnfree` in each `mkHost`

### Comments for Disabled Options
When commenting out packages or configurations, include a reason:
```nix
# direnv # There is some issue with zsh config
# discord # Not working in NN network
```

### System Preferences
- Group related settings together (NSGlobalDomain, finder, dock, etc.)
- Comment out unused sections but keep them for reference
- Add explanatory comments for non-obvious settings

### State Versions
`system.stateVersion` and `home.stateVersion` record the release a machine was first installed with.
Set them once per host and do not bump them when updating nixpkgs (the mini uses `26.05`, the Mac's
home-manager uses `22.05`).

## Git Commit Conventions

Use conventional commit prefixes:

- `fix:` - Adding missing packages, fixing configuration issues, bug fixes
- `chore:` - Maintenance tasks, updates to flake lock, dependency updates
- `feat:` - New features or major configuration additions
- `refactor:` - Restructuring without behavior changes
- `docs:` - Documentation updates

**Examples:**
```
fix: add copilot-cli, opencode, wakatime-cli to brew packages
chore: update nixpkgs, nix-darwin, and home-manager to latest revisions
feat: enable touch id for sudo
refactor: align flake, darwin and hosts with mkHost pattern
```

## Common Patterns

### Adding a New Package
1. Determine package source (nixpkgs, homebrew, cask, or mas)
2. Add to the appropriate place:
   - macOS: `darwin/m2pro.nix` (machine specific) or `darwin/darwin-configuration.nix` (shared)
   - NixOS: `modules/programs/packages.nix` or the host's `hosts/<host>/default.nix`
3. Preview with `make dry` (do **not** apply; see Critical Rules)
4. Commit with `fix:` prefix

### Adding a New Host
1. **macOS**: add `darwin/<host>.nix` and a `mkHost` entry in `darwin/default.nix`
   (set `hostVars = { user = "..."; }` if the user differs from the flake default)
2. **NixOS**: create `hosts/<host>/default.nix` and `hardware-configuration.nix`, then add a `mkHost`
   entry in `hosts/default.nix`. It uses unstable unless `pkgsInput`/`hmInput` are set
3. Set `NH_DARWIN_FLAKE` / `NH_OS_FLAKE` to `<repo path>#<host>` in that host's config
4. Set the host's own `system.stateVersion`
5. Run `make check`

### Creating a New Module
1. **Darwin**: create a file in `darwin/modules/` and import it in `darwin/modules/default.nix`
2. **NixOS**: create a file in the matching `modules/<category>/` folder, add it to that folder's
   `default.nix`, and import the folder from the host with `(import ../../modules/<category>)`
3. Follow existing module patterns and add a header comment showing the file hierarchy

### Updating Dependencies
1. Run `make update` (or `make update CHANNEL=<input>` for one input)
2. Run `make dry` (do **not** apply; see Critical Rules)
3. Test that the system still works correctly
4. Commit with `chore:` prefix

## Variable Naming

- `vars` - User-specific variables (username, host name), merged per host in `mkHost`
- `pkgs` - Nixpkgs package set
- `inputs` - Flake inputs (nixpkgs, nixpkgs-stable, home-manager, home-manager-stable, darwin)

## Error Handling

No explicit error handling in Nix config files. Common issues:

1. **Architecture mismatch**: Set `system` in `/etc/nix/nix.conf`
2. **Certificate errors**: Set `ssl-cert-file` in `/etc/nix/nix.conf` and `NIX_SSL_CERT_FILE` in LaunchDaemon plist
3. **Nix daemon issues**: Restart with `sudo launchctl kickstart -k system/org.nixos.nix-daemon`
4. **`No installable specified` from nh**: `NH_DARWIN_FLAKE` / `NH_OS_FLAKE` is not set in the current shell; open a new session

## Best Practices

1. **Keep configurations modular**: Use `modules/` (NixOS) and `darwin/modules/` (macOS) for reusable configs
2. **Document workarounds**: Add comments for packages that don't work in Nix
3. **Test before committing**: Run `make check` and `make dry` (do **not** apply; see Critical Rules)
4. **Maintain flake.lock**: Commit lock file updates separately from feature changes
5. **Use shared configs**: Put common settings in `darwin/darwin-configuration.nix` or `hosts/configuration.nix`
6. **Machine-specific only**: Keep machine-specific packages in the host file (`m2pro.nix`, `hosts/mini/default.nix`)
7. **Garbage collection**: Nix automatically runs garbage collection weekly on macOS (configured in darwin-configuration.nix); use `make clean` for `nh` cleanup

## Troubleshooting

See README.md for detailed troubleshooting of:
- M2 architecture recognition issues
- Certificate errors in corporate environments
- Nix daemon restart procedures
