# Dotfiles

Nix flake for my machines, managed with [nix-darwin](https://github.com/LnL7/nix-darwin) (macOS), NixOS and [home-manager](https://github.com/nix-community/home-manager) (as a system module).

| Host | OS | Flake output |
| --- | --- | --- |
| MacBook M2 Pro | macOS (aarch64) | `darwinConfigurations.MacBookM2Pro` |
| Mac mini | NixOS (x86_64) | `nixosConfigurations.mini` |

The old Intel macOS `MacMini` profile is disabled in `darwin/default.nix`.

## Structure

```
flake.nix            # inputs, shared vars, outputs
Makefile             # make switch / dry / check / update / clean
darwin/              # macOS hosts (default.nix, darwin-configuration.nix, <host>.nix, modules/)
hosts/               # NixOS hosts (default.nix, configuration.nix, <host>/)
modules/             # NixOS modules (desktops, programs, services, ...), each with a default.nix
```

`nixpkgs` follows `nixos-unstable`; `home-manager` and `nix-darwin` follow their `master` branches and share that `nixpkgs`.

## Install (macOS)

```sh
# 1. Optionally, set the path to your custom certificate
export NIX_INSTALLER_SSL_CERT_FILE=/path/to/your/certificate.pem

# 2. Install `nix` with determinate.systems installer
curl --proto '=https' --tlsv1.2 -sSf -L https://install.determinate.systems/nix | sh -s -- install

# 3. Install `nix-darwin` with flake
nix run nix-darwin -- switch --flake ".#MacBookM2Pro"
```

## Install (NixOS mini)

```sh
git clone <repo> /etc/nixos && cd /etc/nixos
sudo nixos-rebuild switch --flake ".#mini"
```

## Daily use

`make` detects the platform and uses [nh](https://github.com/nix-community/nh). It reads the flake and host from `NH_DARWIN_FLAKE` (macOS) or `NH_OS_FLAKE` (NixOS), which are set in the system configuration. Open a new shell after the first rebuild to pick them up.

```sh
make            # list targets
make dry        # preview what a switch would change
make switch     # apply the configuration for this machine
make rollback   # switch back to the previous generation
make check      # evaluate all flake outputs (nix flake check --no-build)
make update     # update all flake inputs (or: make update CHANNEL=nixpkgs)
make clean      # remove old generations, keep the last 5
```

Equivalent plain commands:

```sh
darwin-rebuild switch --flake ".#MacBookM2Pro"   # macOS
sudo nixos-rebuild switch --flake ".#mini"       # NixOS
nix-collect-garbage -d                           # cleanup
```

## Troubleshooting

- Failed to recognize my M2 Pro Macbook system architecture:
  ```sh
  error: a 'aarch64-darwin' with features {} is required to build '/nix/store/31l4y3kn5cf5a9xpp4q65rkpdm0kx2sr-activate-system-start.drv', but I am a 'x86_64-darwin' with features {apple-virt, benchmark, big-parallel, nixos-test}
  ```
  It happened on my M2 Pro Macbook. I had to explicitly set the `system` to `aarch64-darwin` in `/etc/nix/nix.conf`

- Downloads or git fetches fail with a certificate error, depending on the network:
  ```sh
  warning: error: unable to download 'https://cache.nixos.org/8n8a23azcm8smr1q6xk77jb2pgxa518f.narinfo': SSL peer certificate or SSH remote key was not OK (60); retrying in 310 ms
  error: SSL certificate OpenSSL verify result: unable to get local issuer certificate (20)
  ```
  A corporate network can re-sign HTTPS with the employer's own root CA, while other networks serve public certificates. Nix trusts only one bundle, so a bundle with just the employer's root fails everywhere else, and one with just public CAs fails at work.

  The configuration builds that bundle on every switch (`system.activationScripts.extraActivation` in `darwin/darwin-configuration.nix`): the nixpkgs public CAs plus every `/etc/nix/certs/*-root.crt`. The employer's root is not stored in this repo. Put it on the machine before the first switch:
  ```sh
  sudo mkdir -p /etc/nix/certs
  sudo cp /path/to/employer-root.crt /etc/nix/certs/employer-root.crt
  sudo chmod 644 /etc/nix/certs/employer-root.crt
  ```
  The file must be world-readable and live outside your home directory, because the build users (`_nixbld*`) cannot read your home and nixpkgs silently falls back to its own CA list. The configuration points `ssl-cert-file` in `nix.conf` and `NIX_SSL_CERT_FILE` / `NIX_GIT_SSL_CAINFO` of the daemon at `/etc/nix/certs/ca.crt`, so nothing needs editing by hand.

  Before the first switch with this configuration (or when you cannot switch), build the bundle once by hand and restart the daemon:
  ```sh
  cat "$(nix build nixpkgs#cacert --no-link --print-out-paths)/etc/ssl/certs/ca-bundle.crt" \
      /etc/nix/certs/employer-root.crt | sudo tee /etc/nix/certs/ca.crt > /dev/null
  sudo chmod 644 /etc/nix/certs/ca.crt
  sudo launchctl kickstart -k system/org.nixos.nix-daemon
  ```
  Check it with `nix flake metadata github:nixos/nixpkgs`, which should print no certificate warnings.

## References

- [Nix-Darwin Fresh Install guide](https://github.com/MatthiasBenaets/nix-config/blob/vanilla/darwin.org) by [Matthias Benaets](https://github.com/MatthiasBenaets)
- [Determinate Nix Installer](https://github.com/DeterminateSystems/nix-installer)
- [nix-darwin](https://github.com/LnL7/nix-darwin)