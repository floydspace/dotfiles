#
#  Install the prebuilt OpenCode release instead of the (older) nixpkgs build
#  Wrapper, completions and checks are copied from pkgs/by-name/op/opencode/package.nix
#
#  flake.nix
#   └─ ./overlays
#       └─ opencode.nix *
#

{ inputs }:

final: prev:
let
  version = "2.6.3";
  isDarwin = prev.stdenv.hostPlatform.isDarwin;

  assets = {
    aarch64-darwin = {
      file = "opencode-darwin-arm64.zip";
      hash = "sha256-cccFERKtGf4tTtfENR/lx3GAp0y+aTcqtDqzxl3+304=";
    };
    x86_64-linux = {
      file = "opencode-linux-x64.tar.gz";
      hash = "sha256-JpWf1m2WxdkkHTCHJamKv97OGTcXQZj1pABBiy9KfTA=";
    };
  };
  asset = assets.${prev.stdenv.hostPlatform.system} or (throw "opencode overlay: unsupported system");

  # TODO: the app bundles its own CLI (Contents/Resources/opencode-cli, same version).
  # Consider exposing it as bin/opencode here instead of a separate CLI download on
  # the Mac. First check it is equivalent to the standalone CLI (wrapper env, completions);
  # the mini still needs the standalone package.
  desktopDarwin = prev.stdenvNoCC.mkDerivation {
    pname = "opencode-desktop";
    inherit version;

    src = prev.fetchurl {
      url = "https://github.com/anomalyco/opencode/releases/download/v${version}/opencode-desktop-mac-arm64.dmg";
      hash = "sha256-cXXCJYlgL5XUczO3RZTyRe9yW0BREqF6LQMmDIj9dXQ=";
    };

    # Since 2.6.0 the dmg is APFS, which undmg cannot unpack
    nativeBuildInputs = [ prev._7zz prev.makeBinaryWrapper ];

    unpackPhase = ''
      runHook preUnpack
      7zz x -snld -y $src
      runHook postUnpack
    '';

    sourceRoot = ".";

    installPhase = ''
      runHook preInstall
      mkdir -p $out/Applications $out/bin
      cp -R *.app $out/Applications/
      makeWrapper $out/Applications/OpenCode.app/Contents/MacOS/OpenCode $out/bin/opencode-desktop
      runHook postInstall
    '';

    # The app is signed and notarized; do not let fixup modify the bundle
    dontFixup = true;

    meta = {
      description = "AI coding agent built for the terminal (desktop app)";
      homepage = "https://opencode.ai";
      changelog = "https://github.com/anomalyco/opencode/releases/tag/v${version}";
      license = prev.lib.licenses.mit;
      sourceProvenance = [ prev.lib.sourceTypes.binaryNativeCode ];
      platforms = [ "aarch64-darwin" ];
      mainProgram = "opencode-desktop";
    };
  };
in
{
  # Other systems keep the nixpkgs build, which needs the nixpkgs opencode (its node_modules)
  opencode-desktop =
    if isDarwin then desktopDarwin else prev.opencode-desktop.override { opencode = prev.opencode; };

  opencode = prev.stdenvNoCC.mkDerivation {
    pname = "opencode";
    inherit version;

    src = prev.fetchurl {
      url = "https://github.com/anomalyco/opencode/releases/download/v${version}/${asset.file}";
      inherit (asset) hash;
    };

    nativeBuildInputs = [
      prev.unzip
      prev.installShellFiles
      prev.makeBinaryWrapper
    ] ++ prev.lib.optionals (!isDarwin) [
      prev.autoPatchelfHook
    ];

    buildInputs = prev.lib.optionals (!isDarwin) [
      prev.stdenv.cc.cc.lib
    ];

    unpackPhase = ''
      runHook preUnpack
      mkdir src
      ${if isDarwin then "unzip $src -d src" else "tar xzf $src -C src"}
      runHook postUnpack
    '';

    sourceRoot = "src";

    installPhase = ''
      runHook preInstall
      install -Dm755 opencode $out/bin/opencode
      wrapProgram $out/bin/opencode \
        --set OPENCODE_DISABLE_AUTOUPDATE true \
        --suffix PATH : ${prev.lib.makeBinPath [ prev.ripgrep ]} \
        ${if isDarwin
          then "--prefix PATH : ${prev.lib.makeBinPath [ prev.sysctl ]}"
          else "--prefix LD_LIBRARY_PATH : ${prev.lib.makeLibraryPath [ prev.stdenv.cc.cc prev.wayland ]}"}
      runHook postInstall
    '';

    # Completions need to run the binary at build time; on Linux that fails in the sandbox, so Darwin only
    postInstall = prev.lib.optionalString (isDarwin && prev.stdenv.buildPlatform.canExecute prev.stdenv.hostPlatform) ''
      export HOME=$(mktemp -d)
      installShellCompletion --cmd opencode \
        --bash <($out/bin/opencode --completions bash) \
        --zsh <($out/bin/opencode --completions zsh) \
        --fish <($out/bin/opencode --completions fish)
    '';

    nativeInstallCheckInputs = [ prev.versionCheckHook prev.writableTmpDirAsHomeHook ];
    doInstallCheck = true;
    versionCheckKeepEnvironment = [ "HOME" "OPENCODE_DISABLE_MODELS_FETCH" ];
    versionCheckProgramArg = "--version";

    # The bun-compiled binary embeds its payload; stripping or fixup breaks it
    dontStrip = true;
    dontFixup = isDarwin;

    meta = {
      description = "AI coding agent built for the terminal";
      homepage = "https://github.com/anomalyco/opencode";
      changelog = "https://github.com/anomalyco/opencode/releases/tag/v${version}";
      license = prev.lib.licenses.mit;
      platforms = builtins.attrNames assets;
      sourceProvenance = [ prev.lib.sourceTypes.binaryNativeCode ];
      mainProgram = "opencode";
    };
  };
}
