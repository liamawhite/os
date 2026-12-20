# httpcore2 2.13.1's Trio HTTP/2 cancellation tests can fail on Darwin.
# Remove when both timeout tests pass reliably in the Darwin Nix sandbox.
final: prev: {
  pythonPackagesExtensions = prev.pythonPackagesExtensions ++ [
    (_: pythonPrev: {
      httpcore2 = pythonPrev.httpcore2.overridePythonAttrs (old: {
        pytestFlags = (old.pytestFlags or [ ]) ++ final.lib.optionals final.stdenv.hostPlatform.isDarwin [
          "--deselect=tests/httpcore2/test_cancellations.py::test_h2_timeout_during_request[trio]"
          "--deselect=tests/httpcore2/test_cancellations.py::test_h2_timeout_during_response[trio]"
        ];
      });
    })
  ];
}
