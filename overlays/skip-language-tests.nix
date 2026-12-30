# Always skip standard Go and Python test suites in this package set.
# Python import checks remain enabled. Custom builders/phases and independent
# flake package sets can still run tests.
final: prev:
let
  testFlags = {
    doCheck = false;
    doInstallCheck = false;
  };

  withoutTests = builder:
    (prev.lib.extendMkDerivation {
      constructDrv = builder;
      extendDrvArgs = _: _: testFlags;
    }) // prev.lib.optionalAttrs (builtins.isAttrs builder && builder ? override) {
      override = args: withoutTests (builder.override args);
    };

  # Unversioned Go builders are aliases of these versioned builders.
  goBuilders = builtins.filter
    (name: builtins.match "buildGo[0-9]+Module" name != null)
    (builtins.attrNames prev);
in
prev.lib.genAttrs goBuilders (name: withoutTests prev.${name}) // {
  pythonPackagesExtensions = prev.pythonPackagesExtensions ++ [
    (_: pythonPrev:
      let
        # Apply flags after Python's doCheck-to-doInstallCheck conversion.
        # This also covers overridePythonAttrs calls that re-enable doCheck.
        stdenv = pythonPrev.python.stdenv // {
          mkDerivation = withoutTests pythonPrev.python.stdenv.mkDerivation;
        };
      in {
        buildPythonPackage = pythonPrev.buildPythonPackage.override { inherit stdenv; };
        buildPythonApplication = pythonPrev.buildPythonApplication.override { inherit stdenv; };
      })
  ];
  # pythonImportsCheck uses its own phase and remains enabled.
}
