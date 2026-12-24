#
#  Home Manager option for T3 Code's desktop-settings.json
#
#  flake.nix
#   └─ ./darwin
#       └─ ./modules
#           ├─ ai-tools.nix
#           └─ t3code-desktop-settings.nix *
#
#  Upstream programs.t3code has no option for this file. It holds desktop-only
#  settings such as customFrontend. Candidate for an upstream home-manager PR.
#

{ config, lib, pkgs, ... }:

let
  cfg = config.programs.t3code;
  jsonFormat = pkgs.formats.json { };
in
{
  options.programs.t3code.desktopSettings = lib.mkOption {
    inherit (jsonFormat) type;
    default = { };
    example = lib.literalExpression ''
      {
        customFrontend.directory = "/path/to/frontend/build";
      }
    '';
    description = ''
      Desktop settings written to {file}`~/.t3/userdata/desktop-settings.json`.

      They are merged into the existing file at activation. Each top-level key
      replaces the key on disk, so a nested value such as `customFrontend`
      never keeps fields from an earlier selection. Other keys that the app
      saved are kept.
    '';
  };

  config = lib.mkIf (cfg.enable && cfg.desktopSettings != { }) {
    home.activation.t3codeDesktopSettingsActivation = lib.hm.dag.entryAfter [ "linkGeneration" ] (
      lib.hm.generators.mkImpureConfigMerger {
        inherit pkgs;
        format = "json";
        empty = "{}";
        jqOperation = "$dynamic + $static";
        path = "${config.home.homeDirectory}/.t3/userdata/desktop-settings.json";
        mode = "600";
        staticSettings = jsonFormat.generate "t3code-desktop-settings" cfg.desktopSettings;
      }
    );
  };
}
