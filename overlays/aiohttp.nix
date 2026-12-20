# aiohttp 3.14.5 reports unclosed sockets during test garbage collection
# on Darwin. Its shared /tmp also makes pytest clean up stale worker files.
# Remove when stock aiohttp passes its tests in the Darwin Nix sandbox.
final: prev: {
  pythonPackagesExtensions = prev.pythonPackagesExtensions ++ [
    (_: pythonPrev: {
      aiohttp = pythonPrev.aiohttp.overridePythonAttrs (old: {
        preCheck = (old.preCheck or "") + final.lib.optionalString final.stdenv.hostPlatform.isDarwin ''
          aiohttpTestDir="$(mktemp -d /tmp/aiohttp.XXXXXX)"
          pytestFlagsArray+=(--basetemp "$aiohttpTestDir")
        '';
        postCheck = (old.postCheck or "") + final.lib.optionalString final.stdenv.hostPlatform.isDarwin ''
          rm -rf "$aiohttpTestDir"
        '';
        pytestFlags = (old.pytestFlags or [ ]) ++ final.lib.optionals final.stdenv.hostPlatform.isDarwin [
          "-W"
          "ignore:Exception ignored while finalizing socket:pytest.PytestUnraisableExceptionWarning"
        ];
      });
    })
  ];
}
