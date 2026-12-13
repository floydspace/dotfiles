#
#  Install the prebuilt T3 Code release instead of the (older) nixpkgs build
#
#  flake.nix
#   └─ ./overlays
#       └─ t3code.nix *
#

{ inputs }:

final: prev: {
  t3code = prev.stdenvNoCC.mkDerivation rec {
    pname = "t3code";
    version = "0.1.17-nightly.20261213.6158";

    src = prev.fetchurl {
      url = "https://github.com/pingdotgg/t3code/releases/download/v${version}/T3-Code-${version}-arm64.dmg";
      hash = "sha256-Fe/WJduN0R34ZcP/Xdmpam1B4X2JMLOL1GPYshwyAU8=";
    };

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

    meta = {
      description = "Control plane for coding agents";
      homepage = "https://t3.codes";
      platforms = [ "aarch64-darwin" ];
    };
  };
}
