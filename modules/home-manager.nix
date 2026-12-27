{tinyvoice, ...}: {
  # TinyVoice is built from its own flake (../Tinyvoice). Its overlay adds
  # tinyvoice-app (the .app bundle), tinyvoice (CLI), whisper-cli and
  # apple-cleanup to pkgs.
  nixpkgs.overlays = [
    tinyvoice.overlays.default
    (final: prev: {
      # Colima's krunkit backend pulls in gfxstream 0.1.2, whose Darwin code
      # passes an extra pointer level to the IOSurface APIs.
      gfxstream = prev.gfxstream.overrideAttrs (old: {
        postPatch =
          (old.postPatch or "")
          + ''
            substituteInPlace host/gl/glestranslator/EGL/MacNative.m \
              --replace-fail 'IOSurfaceRef* surface = (IOSurfaceRef*)iosurface;' \
                             'IOSurfaceRef surface = (IOSurfaceRef)iosurface;'
          '';
      });
    })
  ];

  home-manager = {
    # Use the same nixpkgs-unstable instance as nix-darwin for all HM packages.
    useGlobalPkgs = true;
    useUserPackages = true;

    # Existing files (e.g. old symlinks) are moved aside instead of aborting.
    backupFileExtension = "hm-backup";
    overwriteBackup = true;

    users.mlabrecqu = import ../home;
  };
}
