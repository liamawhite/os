{ lib, buildGoModule, fetchFromGitHub, gitMinimal }:

buildGoModule rec {
  pname = "workstreams";
  version = "1.1.0";

  src = fetchFromGitHub {
    owner = "liamawhite";
    repo = "workstreams";
    rev = "v${version}";
    sha256 = "sha256-TWOemsGdzemRSQi0K/7nDAL2ZOOBl/jG29lNGmqQ6S8=";
  };

  vendorHash = "sha256-7HRl2NDMAHavukMRfOw6pdMpJx1KEHXpgP/zeBP6okY=";

  nativeCheckInputs = [ gitMinimal ];
  subPackages = [ "." ];

  ldflags = [
    "-X github.com/liamawhite/workstreams/cmd.Version=v${version}"
    "-X github.com/liamawhite/workstreams/cmd.Commit=${src.rev}"
  ];

  checkPhase = ''
    runHook preCheck
    go test ./...
    runHook postCheck
  '';

  postInstall = ''
    install -Dm644 workstreams.sh "$out/share/workstreams/workstreams.sh"
  '';

  meta = with lib; {
    description = "Manage home repositories, workstreams, and features";
    homepage = "https://github.com/liamawhite/workstreams";
    license = licenses.asl20;
    maintainers = [ ];
    platforms = platforms.unix;
  };
}
