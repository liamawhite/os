# Blender 5.3.1 rewrote the Xcode linker block, so the final platform_apple
# hunk in nixpkgs' Darwin patch no longer applies. Remove when stock Blender
# builds on Darwin.
final: prev: {
  blender = prev.blender.overrideAttrs (old: final.lib.optionalAttrs final.stdenv.hostPlatform.isDarwin {
    patches = map (patch:
      if baseNameOf (toString patch) == "darwin.patch"
      then final.runCommand "blender-darwin.patch" { } ''
        awk '
          /^@@ -411,12 \+403,12 @@/ { skip = 1; next }
          /^diff --git / { skip = 0 }
          !skip { print }
        ' ${patch} > "$out"
      ''
      else patch
    ) old.patches;
    postPatch = old.postPatch + ''
      substituteInPlace build_files/cmake/platform/platform_apple.cmake \
        --replace-fail 'if('"${"$"}"'{XCODE_VERSION} VERSION_GREATER_EQUAL 26.4)' \
          'if(XCODE_VERSION VERSION_GREATER_EQUAL 26.4)'
    '';
  });
}
