{ nix-ai-tools, mattpocock-skills, ... }:

{
  nixpkgs.overlays = [
    (import ./nix-ai-tools.nix)
    (import ./mermaid-cli.nix)
    (import ./aiohttp.nix)
    (import ./jolt-physics.nix)
    (import ./opentimelineio.nix)
    (import ./blender.nix)
    (import ./minikube.nix)
    (import ./gfxstream.nix)
    (import ./skip-language-tests.nix)
    (final: prev: {
      worktree = prev.callPackage ./worktree.nix { };
      workstreams = prev.callPackage ./workstreams.nix { };
      kubetype-gen = prev.callPackage ./kubetype-gen.nix { };
      mattpocock-skills = prev.callPackage ./mattpocock-skills.nix { src = mattpocock-skills; };
      # Add nix-ai-tools packages to pkgs
      nix-ai-tools = nix-ai-tools;
    })
  ];
}
