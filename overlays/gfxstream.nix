# gfxstream 0.1.2's MacNative.m adds an extra pointer level to IOSurfaceRef,
# causing Clang to reject calls to the macOS IOSurface APIs. Remove when
# upstream uses IOSurfaceRef directly and stock gfxstream builds on Darwin.
# https://android.googlesource.com/platform/hardware/google/gfxstream/+/refs/heads/main/host/gl/glestranslator/EGL/MacNative.m
final: prev: {
  gfxstream = prev.gfxstream.overrideAttrs (old: {
    postPatch = (old.postPatch or "") + final.lib.optionalString final.stdenv.hostPlatform.isDarwin ''
      substituteInPlace host/gl/glestranslator/EGL/MacNative.m \
        --replace-fail 'IOSurfaceRef* surface = (IOSurfaceRef*)iosurface;' \
          'IOSurfaceRef surface = (IOSurfaceRef)iosurface;'
    '';
  });
}
