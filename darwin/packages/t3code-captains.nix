#
#  Captains custom frontend for T3 Code
#
#  flake.nix
#   └─ ./darwin
#       ├─ ./modules/ai-tools.nix
#       └─ ./packages/t3code-captains.nix *
#

{ lib
, stdenvNoCC
, fetchFromGitHub
, fetchPnpmDeps
, git
, nodejs_26
, pnpm_12
, pnpmConfigHook
, t3code
}:

let
  desktopVersion = lib.removePrefix "v" t3code.version;
  # Like install.sh, use the matching patch if available or fall back to the
  # newest older one. Each pin pairs an upstream patch with its own source tag.
  pins = {
    "0.1.18" = {
      sourceHash = "sha256-XZCFcfX3hXEYxmWjqo+18tLf/pGuvkUye1K8WXK9L04=";
      depsHash = "sha256-jdB2vr6y5a+7HOGeqBgiJ0xUC4uQhhZShCF3ud530ro=";
    };
    "0.1.18-nightly.20261223.6652" = {
      sourceHash = "sha256-4k8ZIPCFZ+z34tvqTJzgNVSzZAKY67veCiN+KJpvqzA=";
      depsHash = "sha256-CjFca97yqMP3leLA9Xq08s9zm1OsmS2tUdTu5mfCQHE=";
    };
  };
  # A release sorts after nightlies with the same base version.
  sortVersion = v: if lib.hasInfix "-" v then v else "${v}-release";
  newer = a: b: lib.versionOlder (sortVersion b) (sortVersion a);
  version = lib.findFirst
    (candidate: !(newer candidate desktopVersion))
    (throw "Captains has no pinned frontend for T3 Code ${desktopVersion} or earlier.")
    (lib.sort newer (builtins.attrNames pins));
  pin = pins.${version};
  patch = pin.patch or "${captains}/src/patches/${version}.patch";

  captains = fetchFromGitHub {
    owner = "SoulSniper-V2";
    repo = "captains";
    rev = "5196570ea0725d8d9931cdcb8a0ff670dafd5491";
    hash = "sha256-WoeqdIz6J+yGiTxABcJKi0VNlPnUVHJ80ODzuEJhljE=";
  };
in
lib.warnIf (version != desktopVersion)
  "Captains: using the pinned frontend for ${version} with T3 Code ${desktopVersion}."
stdenvNoCC.mkDerivation (finalAttrs: {
  pname = "t3code-captains";
  inherit version;

  # nix-packages ships a prebuilt desktop app from a DMG. Captains patches TSX
  # files, so building the custom frontend requires the upstream source tree.
  src = fetchFromGitHub {
    owner = "pingdotgg";
    repo = "t3code";
    tag = "v${version}";
    hash = pin.sourceHash;
  };

  nativeBuildInputs = [
    git
    nodejs_26
    pnpm_12
    pnpmConfigHook
  ];

  pnpmWorkspaces = [ "@t3tools/web..." ];
  pnpmDeps = fetchPnpmDeps {
    inherit (finalAttrs) pname version src pnpmWorkspaces;
    pnpm = pnpm_12;
    fetcherVersion = 5;
    hash = pin.depsHash;
  };

  postPatch = ''
    cp -R ${captains}/src/captains apps/web/src/components/
    chmod -R u+w apps/web/src/components/captains
    git apply ${patch}
  '';

  env = {
    APP_VERSION = version;
    T3CODE_WEB_SOURCEMAP = "0";
  };

  # Build only the patched web workspace. The installed T3 Code app loads this
  # static bundle as a custom frontend and keeps using its existing backend.
  buildPhase = ''
    runHook preBuild
    pnpm --filter @t3tools/web run build
    runHook postBuild
  '';

  installPhase = ''
    runHook preInstall
    test -s apps/web/dist/index.html
    mkdir -p "$out/share/t3code-captains"
    cp -R apps/web/dist/. "$out/share/t3code-captains/"
    install -Dm644 ${captains}/LICENSE "$out/share/doc/t3code-captains/LICENSE"
    runHook postInstall
  '';

  meta = {
    description = "Captains custom frontend for T3 Code";
    homepage = "https://github.com/SoulSniper-V2/captains";
    license = lib.licenses.mit;
    platforms = [ "aarch64-darwin" ];
  };
})
