# Blender's pinned OpenTimelineIO defaults to a universal macOS binary,
# but nixpkgs supplies single-architecture dependencies. Remove when Blender
# builds on Darwin with the stock OpenTimelineIO package.
final: prev: {
  opentimelineio = prev.opentimelineio.overrideAttrs (old: {
    cmakeFlags = (old.cmakeFlags or [ ]) ++ final.lib.optionals final.stdenv.hostPlatform.isDarwin [
      "-DCMAKE_OSX_ARCHITECTURES=${final.stdenv.hostPlatform.darwinArch}"
    ];
  });
}
