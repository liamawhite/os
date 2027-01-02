# On the DocuSign machine, Zscaler blocks some Go module zips fetched from
# proxy.golang.org (403 block page, reason "Sandbox Suspicious", e.g.
# golang.org/x/tools@v0.54.0), so workstreams-<version>-go-modules cannot be
# built from source. Install the prebuilt darwin/arm64 GitHub release instead.
#
# Only applied from hosts/darwin/macbookpro-docusign-2025.nix, after the
# source-built package in overlays/workstreams.nix. The version follows that
# package; bumping it makes this hash fail, so update the hash from
# checksums.txt on the matching GitHub release.
#
# Remove when `nix build .#darwinConfigurations.macbookpro-docusign-2025.pkgs.workstreams.goModules --no-link`
# succeeds on the DocuSign machine without this overlay (the Zscaler block has
# cleared, or workstreams no longer pulls golangci-lint/goimports into its
# module graph), then delete this file and its entry in the host config.
final: prev:
let
  version = prev.workstreams.version;
in
{
  workstreams = final.stdenvNoCC.mkDerivation {
    pname = "workstreams";
    inherit version;

    src = final.fetchurl {
      url = "https://github.com/liamawhite/workstreams/releases/download/v${version}/workstreams_darwin_arm64.tar.gz";
      hash = "sha256-eA1sDmhbe7urdshkq66QWx2CFQM3wxG77lxLyHzb58c=";
    };
    sourceRoot = ".";

    installPhase = ''
      runHook preInstall
      install -Dm755 workstreams "$out/bin/workstreams"
      install -Dm644 workstreams.sh "$out/share/workstreams/workstreams.sh"
      runHook postInstall
    '';

    # Stripping would invalidate the Go linker's ad-hoc code signature.
    dontFixup = true;

    meta = prev.workstreams.meta // {
      platforms = [ "aarch64-darwin" ];
      sourceProvenance = [ final.lib.sourceTypes.binaryNativeCode ];
    };
  };
}
