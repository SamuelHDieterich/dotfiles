{
  flake-file.inputs = {
    # Luciole file manager
    # No nixpkgs follows: the noctalia.cachix.org binary cache only hits with Luciole's own pinned nixpkgs
    luciole.url = "github:noctalia-dev/luciole";
  };
}
