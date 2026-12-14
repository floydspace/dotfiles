#
#  Install the prebuilt T3 Code release instead of the (older) nixpkgs build
#  macOS: the signed desktop app (dmg). Linux: the headless `t3` server release.
#  Runtime wrapper and metadata follow pkgs/by-name/t3/t3code/package.nix
#
#  flake.nix
#   └─ ./overlays
#       ├─ opencode.nix
#       └─ t3code.nix *
#

{ inputs }:

final: prev:
let
  version = "0.1.17-nightly.20261214.6195";
  isDarwin = prev.stdenv.hostPlatform.isDarwin;

  assets = {
    aarch64-darwin = {
      file = "T3-Code-${version}-arm64.dmg";
      hash = "sha256-ZvfdaFABjKC9OSrYIU7nXgA7bnth0Op0kdKnwdphloY=";
    };
    x86_64-linux = {
      file = "t3-${version}-linux-x64.tar.gz";
      hash = "sha256-sNLa2OytH36QeUSUyrz1z80zCvkr5Tj/7qNj07rxrAc=";
    };
  };
  asset = assets.${prev.stdenv.hostPlatform.system} or (throw "t3code overlay: unsupported system");
in
{
  t3code = prev.stdenvNoCC.mkDerivation ({
    pname = "t3code";
    inherit version;

    src = prev.fetchurl {
      url = "https://github.com/pingdotgg/t3code/releases/download/v${version}/${asset.file}";
      inherit (asset) hash;
    };

    meta = {
      description = "Minimal web GUI for coding agents";
      homepage = "https://t3.codes";
      downloadPage = "https://t3.codes/download";
      changelog = "https://github.com/pingdotgg/t3code/releases/tag/v${version}";
      license = prev.lib.licenses.mit;
      sourceProvenance = [ prev.lib.sourceTypes.binaryNativeCode ];
      platforms = builtins.attrNames assets;
    } // prev.lib.optionalAttrs (!isDarwin) {
      # Not set on Darwin: it would change the derivation and rebuild the app
      mainProgram = "t3";
    };
  } // (if isDarwin then {
    nativeBuildInputs = [ prev.undmg ];

    sourceRoot = ".";

    installPhase = ''
      runHook preInstall
      mkdir -p $out/Applications
      cp -R *.app $out/Applications/
      runHook postInstall
    '';

    # The app is signed; do not let fixup modify the bundle
    dontFixup = true;
  } else {
    nativeBuildInputs = [
      prev.autoPatchelfHook
      prev.installShellFiles
      prev.makeBinaryWrapper
    ];

    buildInputs = [ prev.stdenv.cc.cc.lib ];

    # The tarball also vendors musl and other-platform prebuilds
    autoPatchelfIgnoreMissingDeps = true;

    # t3 finds client/ and node_modules/ next to itself, so keep the tree intact
    unpackPhase = ''
      runHook preUnpack
      mkdir src
      tar xzf $src -C src --strip-components=1
      runHook postUnpack
    '';

    sourceRoot = "src";

    installPhase = ''
      runHook preInstall

      mkdir -p $out/libexec $out/bin
      cp -r . $out/libexec/t3code

      makeWrapper $out/libexec/t3code/t3 $out/bin/t3 \
        --prefix PATH : ${prev.lib.makeBinPath [ prev.gh prev.git prev.codex ]} \
        --set-default T3CODE_CLOUDFLARED_PATH ${prev.lib.getExe prev.cloudflared} \
        --set-default T3CODE_TELEMETRY_ENABLED false \
        --set-default T3CODE_RESOURCE_MONITOR_PATH $out/libexec/t3code/resource-monitor/linux-x64/t3-resource-monitor

      runHook postInstall
    '';

    # autoPatchelfHook would only run after postFixup, so patch here to be able to run t3
    dontAutoPatchelf = true;

    postInstall = "autoPatchelf $out" + prev.lib.optionalString (prev.stdenv.buildPlatform.canExecute prev.stdenv.hostPlatform) ''
      export HOME=$(mktemp -d)
      completion_dir=$(mktemp -d)
      for shell in bash fish zsh; do
        if "$out/bin/t3" --completions "$shell" > "$completion_dir/$shell"; then
          if [[ -s "$completion_dir/$shell" ]]; then
            installShellCompletion --cmd t3 --"$shell" "$completion_dir/$shell"
          fi
        fi
      done
    '';

    dontStrip = true;
  }));
}
