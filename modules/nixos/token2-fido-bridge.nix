# Taken from https://github.com/NixOS/nixpkgs/pull/569492
{
  config,
  lib,
  pkgs,
  ...
}:
let
  cfg = config.services.token2-fido-bridge;
  token2-fido-bridge-drv =
    {
      stdenv,
      lib,
      fetchFromGitHub,
      cmake,
      kmod,
      pkg-config,
      pcsclite,
      nix-update-script,
      pname ? "token2-fido-bridge",
    }:

    stdenv.mkDerivation (finalAttrs: {
      inherit pname;
      version = "0.1.4";

      outputs = [
        "out"
      ];

      src = fetchFromGitHub {
        owner = "token2";
        repo = "token2-fido-bridge";
        tag = "v${finalAttrs.version}";
        hash = "sha256-1Csl1bU5vdzNFbJKEXfAG3BVGhaPbZBvdoGDQ477omc=";
      };

      postPatch = ''
        substituteInPlace CMakeLists.txt \
          --replace-fail "/usr/lib/systemd/system" "$out/lib/systemd/system" \
          --replace-fail "/usr/lib/udev/rules.d" "$out/lib/udev/rules.d" \
          --replace-fail "/usr/lib/modules-load.d" "$out/lib/modules-load.d"
        substituteInPlace packaging/token2-fido-bridge.service \
          --replace-fail "/sbin/modprobe" "${lib.makeBinPath [ kmod ]}/modprobe" \
          --replace-fail "/usr/bin/token2-fido-bridge" "$out/bin/token2-fido-bridge"
      '';

      separateDebugInfo = true;
      strictDeps = true;
      __structuredAttrs = true;

      nativeBuildInputs = [
        cmake
        pkg-config
      ];

      buildFeatures = [ "systemd" ];
      buildInputs = [
        pcsclite
      ];

      passthru = {
        updateScript = nix-update-script { };
      };

      meta = {
        description = "use smartcards as FIDO2/WebAuthn keys (PC/SC to USB-HID bridge)";
        homepage = "https://github.com/token2/token2-fido-bridge";
        changelog = "https://github.com/token2/token2-fido-bridge/releases/tag/v${finalAttrs.version}";
        license = lib.licenses.mit;
        mainProgram = "token2-fido-bridge";
        maintainers = [ lib.maintainers.TheOneWithTheBraid ];
        platforms = lib.platforms.linux;
      };
    });
in
{
  options.services.token2-fido-bridge = {
    enable = lib.mkEnableOption "FIDO2 PC/SC to USB-HID bridge (WebAuthn for smartcards)";

    package = (lib.mkPackageOption pkgs "token2-fido-bridge" { }) // {
      default = pkgs.callPackage token2-fido-bridge-drv { };
      defaultText = lib.literalExpression "pkgs.token2-fido-bridge";
    };

    settings = {
      vendorId = lib.mkOption {
        type = lib.types.nullOr lib.types.str;
        default = null;
        example = "0x349E";
        description = "USB vendor ID";
      };

      productId = lib.mkOption {
        type = lib.types.nullOr lib.types.str;
        default = null;
        example = "0x0001";
        description = "USB product ID";
      };

      deviceName = lib.mkOption {
        type = lib.types.nullOr lib.types.str;
        default = null;
        example = "My Virtual Key";
        description = "Device name";
      };
    };
  };

  config = lib.mkIf cfg.enable {
    environment.systemPackages = [ cfg.package ];
    systemd.packages = [ cfg.package ];

    services.udev.packages = [ cfg.package ];

    systemd.services.token2-fido-bridge = {
      environment = {
        FIDO2_BRIDGE_VID = cfg.settings.vendorId;
        FIDO2_BRIDGE_PID = cfg.settings.productId;
        FIDO2_BRIDGE_NAME = cfg.settings.deviceName;
      };
      # have to define again because [Install] in included file not honored
      # https://github.com/NixOS/nixpkgs/issues/81138
      wantedBy = [ "multi-user.target" ];
    };
  };
}
