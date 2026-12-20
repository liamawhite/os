# Jolt Physics 5.6.0 uses MTLPipelineOptionBindingInfo, which is missing
# from the default macOS 14.4 SDK. Its samples and viewer also need the
# standalone Metal shader compiler. Remove when stock Jolt builds on Darwin.
final: prev: {
  jolt-physics = prev.jolt-physics.overrideAttrs (old: {
    buildInputs = (old.buildInputs or [ ]) ++ final.lib.optionals final.stdenv.hostPlatform.isDarwin [
      final.apple-sdk_15
    ];
    cmakeFlags = (old.cmakeFlags or [ ]) ++ final.lib.optionals final.stdenv.hostPlatform.isDarwin [
      "-DTARGET_SAMPLES=OFF"
      "-DTARGET_VIEWER=OFF"
    ];
  });
}
