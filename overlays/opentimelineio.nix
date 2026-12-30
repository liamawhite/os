# Blender replaces OpenTimelineIO's source with commit 31e3101e (0.19 code),
# while retaining the 0.18.1 package version. That variant defaults to a
# universal macOS build, but its minizip dependency is single-architecture.
# Remove only after Blender's actual dependency links without this flag;
# building the standalone pkgs.opentimelineio package does not test it.
final: prev: {
  opentimelineio = prev.opentimelineio.overrideAttrs (old: {
    cmakeFlags = (old.cmakeFlags or [ ]) ++ final.lib.optionals final.stdenv.hostPlatform.isDarwin [
      "-DCMAKE_OSX_ARCHITECTURES=${final.stdenv.hostPlatform.darwinArch}"
    ];
  });
}
