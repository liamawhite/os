# Black 26.5.1's Darwin test run can fail on an unclosed directory iterator
# while pytest cleans up its shared /tmp directory. Remove when stock Black
# passes its tests reliably in the Darwin Nix sandbox.
final: prev: {
  pythonPackagesExtensions = prev.pythonPackagesExtensions ++ [
    (_: pythonPrev: {
      black = pythonPrev.black.overridePythonAttrs (old: {
        preCheck = (old.preCheck or "") + final.lib.optionalString final.stdenv.hostPlatform.isDarwin ''
          blackTestDir="$(mktemp -d /tmp/black.XXXXXX)"
          pytestFlagsArray+=(--basetemp "$blackTestDir")
        '';
        postCheck = (old.postCheck or "") + final.lib.optionalString final.stdenv.hostPlatform.isDarwin ''
          rm -rf "$blackTestDir"
        '';
      });
    })
  ];
}
